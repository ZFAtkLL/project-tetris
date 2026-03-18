import 'package:flutter/services.dart';

/// Sound/haptic manager.
/// Uses system sounds & haptics immediately. 
/// Real audio files can be dropped into assets/sounds/ in future.
class SoundManager {
  static bool isSoundEnabled = true;

  static void playRotate() {
    if (!isSoundEnabled) return;
    HapticFeedback.lightImpact();
  }

  static void playMove() {
    if (!isSoundEnabled) return;
    HapticFeedback.selectionClick();
  }

  static void playDrop() {
    if (!isSoundEnabled) return;
    HapticFeedback.mediumImpact();
  }

  static void playLineClear() {
    if (!isSoundEnabled) return;
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.click);
  }

  static void playGameOver() {
    if (!isSoundEnabled) return;
    HapticFeedback.vibrate();
  }

  static void playHold() {
    if (!isSoundEnabled) return;
    HapticFeedback.lightImpact();
  }
}
