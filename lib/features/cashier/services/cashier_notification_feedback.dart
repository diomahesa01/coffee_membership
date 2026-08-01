import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';
import '../models/cashier_notification_settings.dart';

class CashierNotificationFeedback {
  final CashierNotificationSettings settings;

  const CashierNotificationFeedback({required this.settings});

  Future<void> newOrder() => _play(
        sound: SystemSoundType.alert,
        vibrateMs: 250,
      );

  Future<void> paymentSuccess() => _play(
        sound: SystemSoundType.alert,
        vibrateMs: 100,
      );

  Future<void> refundSuccess() => _play(
        sound: SystemSoundType.alert,
        vibrateMs: 250,
      );

  Future<void> appUpdate() => _play(
        sound: SystemSoundType.alert,
        vibrateMs: 250,
      );

  Future<void> _play({
    required SystemSoundType sound,
    required int vibrateMs,
  }) async {
    if (settings.soundEnabled) {
      try {
        await SystemSound.play(sound);
      } catch (_) {}
    }
    if (settings.vibrateEnabled) {
      try {
        if (await Vibration.hasVibrator()) {
          Vibration.vibrate(duration: vibrateMs);
        }
      } catch (_) {}
    }
  }
}
