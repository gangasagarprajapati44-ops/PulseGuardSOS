import 'dart:js_interop';

@JS('speechSynthesis.speak')
external void _jsSpeak(JSAny utterance);

@JS('speechSynthesis.cancel')
external void _jsCancel();

@JS('SpeechSynthesisUtterance')
external JSAny _createUtterance(JSString text);

@JS()
extension type _UtteranceExt(JSObject _) implements JSObject {
  external set lang(JSString value);
  external set rate(JSNumber value);
  external set pitch(JSNumber value);
  external set volume(JSNumber value);
}

void speakWebLine(String text) {
  try {
    _jsCancel();
    final raw = _createUtterance(text.toJS);
    final utterance = raw as _UtteranceExt;
    utterance.lang = 'hi-IN'.toJS;
    utterance.rate = 0.98.toJS;
    utterance.pitch = 1.0.toJS;
    utterance.volume = 1.0.toJS;
    _jsSpeak(raw);
  } catch (_) {}
}

void stopWebSpeech() {
  try {
    _jsCancel();
  } catch (_) {}
}
