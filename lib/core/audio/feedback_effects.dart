import 'package:flutter/services.dart';

/// Optional light haptics and system click sounds for student feedback.
///
/// Uses only Flutter platform [SystemSound] / [HapticFeedback] — no bundled
/// commercial audio. Fully silent when [effectsVolume] is 0.
class FeedbackEffects {
  const FeedbackEffects._();

  static void tap({required double effectsVolume, bool haptics = true}) {
    if (effectsVolume <= 0) return;
    if (haptics) HapticFeedback.selectionClick();
    SystemSound.play(SystemSoundType.click);
  }

  static void correct({required double effectsVolume, bool haptics = true}) {
    if (effectsVolume <= 0) return;
    if (haptics) HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);
  }

  static void incorrect({required double effectsVolume, bool haptics = true}) {
    if (effectsVolume <= 0) return;
    if (haptics) HapticFeedback.selectionClick();
  }

  static void reward({required double effectsVolume, bool haptics = true}) {
    if (effectsVolume <= 0) return;
    if (haptics) HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click);
  }
}
