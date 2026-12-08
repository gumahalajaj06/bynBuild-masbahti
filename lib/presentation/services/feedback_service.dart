import 'package:flutter/services.dart';

/// Haptics and optional click sound. Failures are swallowed on purpose:
/// a device without a vibrator must never break counting.
class FeedbackService {
  static Future<void> tap({required bool haptics, required bool sound}) async {
    try {
      if (haptics) await HapticFeedback.lightImpact();
      if (sound) await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> goal({required bool haptics}) async {
    try {
      if (haptics) await HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  static Future<void> select({required bool haptics}) async {
    try {
      if (haptics) await HapticFeedback.selectionClick();
    } catch (_) {}
  }
}
