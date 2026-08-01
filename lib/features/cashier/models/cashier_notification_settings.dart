class CashierNotificationSettings {
  final bool soundEnabled;
  final bool vibrateEnabled;

  const CashierNotificationSettings({
    required this.soundEnabled,
    required this.vibrateEnabled,
  });

  factory CashierNotificationSettings.defaults() =>
      const CashierNotificationSettings(soundEnabled: true, vibrateEnabled: true);

  CashierNotificationSettings copyWith({
    bool? soundEnabled,
    bool? vibrateEnabled,
  }) {
    return CashierNotificationSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrateEnabled: vibrateEnabled ?? this.vibrateEnabled,
    );
  }
}
