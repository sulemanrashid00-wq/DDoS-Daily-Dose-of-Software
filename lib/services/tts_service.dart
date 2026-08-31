import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'tts_stub.dart' if (dart.library.html) 'tts_web.dart' as web_tts;

/// Dual-layer, web-compatible Text-To-Speech engine.
///
/// Layer 1: `flutter_tts` (native + its own web delegate).
/// Layer 2: Raw HTML5 Web Speech Synthesis (`window.speechSynthesis`)
///          via `package:web` + `dart:js_interop`, used as a seamless
///          fallback whenever `flutter_tts` throws or silently fails on web
///          (browser autoplay policies / uninitialized synthesis delegates).
///
/// Long articles are split into sentence chunks before speaking. This avoids
/// the well-known Web Speech cut-off bug on long utterances and gives us
/// reliable Pause / Resume on every platform.
class TTSService {
  static final TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;

  final FlutterTts _flutterTts = FlutterTts();

  bool _isPlaying = false;
  bool _isPaused = false;
  bool _usingWebFallback = false;

  List<String> _chunks = const [];
  int _chunkIndex = 0;
  String _lastText = '';

  /// Wall-clock elapsed reading time, driven by a 1s ticker.
  Duration _elapsed = Duration.zero;
  Timer? _ticker;

  /// Watchdog that detects a silent `flutter_tts` failure on web.
  Timer? _webWatchdog;

  /// Emulates pause on platforms whose `pause()` is unsupported.
  bool _pauseWithoutSignal = false;

  /// Notifies the UI about play / pause / stop transitions.
  Function(bool isPlaying)? onStateChanged;

  /// Optional granular tick callback (elapsed updated every second).
  void Function(Duration elapsed)? onTick;

  TTSService._internal() {
    _initTTS();
  }

  void _initTTS() {
    _flutterTts.setStartHandler(() {
      // Only treat as a real start when we are not mid-pause.
      if (!_isPaused) {
        _isPlaying = true;
        onStateChanged?.call(_isPlaying);
      }
    });

    _flutterTts.setCompletionHandler(() => _onChunkDone());
    _flutterTts.setCancelHandler(() {
      if (!_isPaused) {
        _setStopped();
      }
    });

    _flutterTts.setErrorHandler((msg) {
      debugPrint('TTS Error: $msg');
      if (kIsWeb && !_usingWebFallback) {
        // flutter_tts failed mid-flight on web -> switch to the raw
        // Web Speech Synthesis fallback and replay from the current chunk.
        _switchToWebFallback();
      } else {
        _onChunkDone();
      }
    });

    if (!kIsWeb) {
      _flutterTts.setVolume(1.0);
      _flutterTts.setSpeechRate(0.5);
      _flutterTts.setPitch(1.0);
    }
  }

  // ============================================================
  // Public state
  // ============================================================

  bool get isPlaying => _isPlaying;
  bool get isPaused => _isPaused;
  bool get isActive => _isPlaying || _isPaused;
  Duration get elapsed => _elapsed;
  Duration get estimatedTotal {
    final words =
        _lastText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    // ~165 spoken words per minute.
    final seconds =
        (words / 2.75).clamp(4, 24 * 60 * 60).toDouble();
    return Duration(seconds: seconds.round());
  }

  double get progress {
    final total = estimatedTotal.inMilliseconds;
    if (total <= 0) return 0;
    return (_elapsed.inMilliseconds / total).clamp(0.0, 1.0);
  }

  // ============================================================
  // Markdown -> natural prose preprocessing
  // ============================================================

  String _cleanMarkdown(String text) {
    var cleaned = text;

    // Fenced code blocks: read as a "code snippet" separator.
    cleaned = cleaned.replaceAll(RegExp(r'```[\s\S]*?```'), ' Code snippet. ');

    // Images & links: keep the human-readable label, drop the URL.
    cleaned = cleaned.replaceAll(RegExp(r'!\[([^\]]*)\]\([^)]*\)'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'\[([^\]]*)\]\([^)]*\)'), r'$1');

    // Raw URLs.
    cleaned = cleaned.replaceAll(RegExp(r'https?://\S+'), ' ');

    // Heading markers.
    cleaned = cleaned.replaceAll(RegExp(r'^#{1,6}\s', multiLine: true), '');

    // Emphasis: bold, italic, strikethrough, inline code.
    cleaned = cleaned.replaceAll(RegExp(r'\*\*|__|\*|_|~~|`'), '');

    // Blockquotes and horizontal rules.
    cleaned = cleaned.replaceAll(RegExp(r'^>\s?', multiLine: true), '');
    cleaned = cleaned.replaceAll(
        RegExp(r'^\s*([-*_]\s*){3,}\s*$', multiLine: true), '');

    // Task-list checkboxes.
    cleaned = cleaned.replaceAll(RegExp(r'\[\s?[xX]?\s?\]'), '');

    // Table pipes / leftover brackets and parens.
    cleaned = cleaned.replaceAll(RegExp(r'[|]'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'[\[\]()]'), ' ');

    // Collapse whitespace into speakable prose.
    cleaned = cleaned.replaceAll(RegExp(r'[ \t]+'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'\n{2,}'), '. ');
    cleaned = cleaned.replaceAll(RegExp(r'\s*\n\s*'), ' ');

    return cleaned.trim();
  }

  /// Splits clean prose into speakable sentence chunks (~<=220 chars each).
  List<String> _chunkText(String text) {
    if (text.isEmpty) return const [];
    final sentences = text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();

    final chunks = <String>[];
    final buffer = StringBuffer();
    for (final sentence in sentences) {
      if (buffer.isEmpty) {
        buffer.write(sentence.trim());
      } else if (buffer.length + sentence.length <= 220) {
        buffer.write(' ${sentence.trim()}');
      } else {
        chunks.add(buffer.toString());
        buffer
          ..clear()
          ..write(sentence.trim());
      }
    }
    if (buffer.isNotEmpty) chunks.add(buffer.toString());
    return chunks;
  }

  Future<void> speak(String text) async {
    final cleanText = _cleanMarkdown(text);
    if (cleanText.isEmpty) return;

    // Fresh session.
    await stop();
    _lastText = cleanText;
    _chunks = _chunkText(cleanText);
    _chunkIndex = 0;
    _elapsed = Duration.zero;
    _isPaused = false;
    _usingWebFallback = false;
    _pauseWithoutSignal = false;

    _startTicker();
    await _speakCurrentChunk();
  }

  Future<void> _speakCurrentChunk() async {
    if (_chunkIndex >= _chunks.length) {
      _setStopped();
      return;
    }
    final chunk = _chunks[_chunkIndex];

    if (kIsWeb) {
      _armWebWatchdog();
    }

    try {
      await _flutterTts.speak(chunk);
    } catch (e) {
      debugPrint('flutter_tts.speak threw: $e');
      if (kIsWeb) {
        _usingWebFallback = true;
        web_tts.speakWeb(
            chunk, _onWebStart, _onWebChunkDone, _onWebPause, _onWebResume);
      } else {
        _setStopped();
      }
    }
  }

  /// If `flutter_tts` on web never reported "start" shortly after speaking,
  /// it failed silently (common with browser audio-context policies).
  /// Transparently replay the current chunk through the raw Web Speech API.
  void _armWebWatchdog() {
    _webWatchdog?.cancel();
    if (!kIsWeb || _usingWebFallback) return;
    _webWatchdog = Timer(const Duration(milliseconds: 1800), () {
      if (!_isPlaying && !_isPaused) {
        debugPrint(
            'flutter_tts silent failure on web -> falling back to window.speechSynthesis');
        _switchToWebFallback();
      }
    });
  }

  void _switchToWebFallback() {
    _webWatchdog?.cancel();
    _usingWebFallback = true;
    unawaited(_flutterTts.stop());
    if (_chunkIndex < _chunks.length) {
      web_tts.speakWeb(
        _chunks[_chunkIndex],
        _onWebStart,
        _onWebChunkDone,
        _onWebPause,
        _onWebResume,
      );
    }
  }

  Future<void> pause() async {
    if (!isActive || _isPaused) return;
    _isPaused = true;
    _stopTicker();
    onStateChanged?.call(_isPlaying);

    if (_usingWebFallback) {
      web_tts.pauseWebSpeech();
      return;
    }
    try {
      final ok = await _flutterTts.pause();
      // Some platforms report pause as unsupported (ok == false):
      // emulate by stopping; resume will replay the current chunk.
      if (ok == false) {
        _pauseWithoutSignal = true;
        await _flutterTts.stop();
      }
    } catch (_) {
      _pauseWithoutSignal = true;
      try {
        await _flutterTts.stop();
      } catch (_) {}
    }
  }

  Future<void> resume() async {
    if (!_isPaused) return;
    _isPaused = false;
    _startTicker();
    onStateChanged?.call(true);

    if (_usingWebFallback) {
      web_tts.resumeWebSpeech();
      return;
    }
    if (_pauseWithoutSignal) {
      // Engine was force-stopped; replay the current chunk.
      _pauseWithoutSignal = false;
      await _speakCurrentChunk();
      return;
    }
    try {
      await _flutterTts.speak(_chunks[_chunkIndex]);
    } catch (_) {
      await _speakCurrentChunk();
    }
  }

  Future<void> stop() async {
    _webWatchdog?.cancel();
    _stopTicker();
    _isPaused = false;
    _pauseWithoutSignal = false;

    if (_usingWebFallback || kIsWeb) {
      web_tts.stopWebSpeech();
    }
    try {
      await _flutterTts.stop();
    } catch (_) {}
    _setStopped();
  }

  // ============================================================
  // Internal state transitions
  // ============================================================

  void _onWebStart() {
    _webWatchdog?.cancel();
    _isPlaying = true;
    _isPaused = false;
    onStateChanged?.call(true);
  }

  void _onWebPause() {
    _isPaused = true;
    _stopTicker();
    onStateChanged?.call(false);
  }

  void _onWebResume() {
    _isPaused = false;
    _startTicker();
    onStateChanged?.call(true);
  }

  void _onChunkDone() {
    _webWatchdog?.cancel();
    if (_isPaused) return; // completion while paused == engine stopped early
    _chunkIndex++;
    if (_chunkIndex < _chunks.length) {
      unawaited(_speakCurrentChunk());
    } else {
      _setStopped();
    }
  }

  void _onWebChunkDone() => _onChunkDone();

  void _setStopped() {
    _isPlaying = false;
    _isPaused = false;
    _stopTicker();
    onStateChanged?.call(false);
  }

  // ============================================================
  // Elapsed-time ticker
  // ============================================================

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsed += const Duration(seconds: 1);
      onTick?.call(_elapsed);
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }
}

