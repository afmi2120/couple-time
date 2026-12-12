import 'dart:js_interop';

@JS('coupleFeedback')
external void _feedback(JSBoolean sound, JSBoolean vibration);
void playFeedback(bool sound, bool vibration) {
  if (sound || vibration) _feedback(sound.toJS, vibration.toJS);
}
