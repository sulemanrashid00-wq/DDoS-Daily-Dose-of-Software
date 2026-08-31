import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Modern Web Speech Synthesis bridge built on `package:web` + `dart:js_interop`.
/// Replaces the deprecated `dart:html` implementation.

/// True when the browser exposes a SpeechSynthesis engine.
bool get isWebSpeechSupported {
  try {
    web.window.speechSynthesis;
    return true;
  } catch (_) {
    return false;
  }
}

void speakWeb(
  String text,
  void Function() onStart,
  void Function() onComplete,
  void Function() onPause,
  void Function() onResume,
) {
  try {
    // Cancel anything stuck in the queue before starting fresh.
    web.window.speechSynthesis.cancel();

    final utterance = web.SpeechSynthesisUtterance(text);
    utterance.lang = 'en-US';
    utterance.rate = 1.0;
    utterance.pitch = 1.0;
    utterance.volume = 1.0;

    utterance.onstart = ((web.Event _) {
      onStart();
    }).toJS;
    utterance.onend = ((web.Event _) {
      onComplete();
    }).toJS;
    utterance.onerror = ((web.Event _) {
      onComplete();
    }).toJS;
    utterance.onpause = ((web.Event _) {
      onPause();
    }).toJS;
    utterance.onresume = ((web.Event _) {
      onResume();
    }).toJS;

    web.window.speechSynthesis.speak(utterance);
  } catch (_) {
    onComplete();
  }
}

void pauseWebSpeech() {
  try {
    web.window.speechSynthesis.pause();
  } catch (_) {}
}

void resumeWebSpeech() {
  try {
    web.window.speechSynthesis.resume();
  } catch (_) {}
}

void stopWebSpeech() {
  try {
    web.window.speechSynthesis.cancel();
  } catch (_) {}
}
