// Non-web stub: compiled when `dart:html` is NOT available (mobile/desktop).
// Mirrors the API surface of tts_web.dart.

bool get isWebSpeechSupported => false;

void speakWeb(
  String text,
  void Function() onStart,
  void Function() onComplete,
  void Function() onPause,
  void Function() onResume,
) {
  onComplete();
}

void pauseWebSpeech() {}
void resumeWebSpeech() {}
void stopWebSpeech() {}
