import 'package:flutter/services.dart';

void playFeedback(bool sound, bool vibration) {
  if (sound) SystemSound.play(SystemSoundType.click);
  if (vibration) HapticFeedback.lightImpact();
}
