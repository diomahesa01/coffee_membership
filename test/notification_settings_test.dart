import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coffee_membership/features/cashier/providers/cashier_provider.dart';

Future<void> _waitForLoad(CashierNotificationSettingsNotifier notifier) async {
  await notifier.ensureLoaded();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Default settings: Suara ON dan Getar ON saat pertama kali dijalankan',
      () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = CashierNotificationSettingsNotifier();
    await _waitForLoad(notifier);

    expect(notifier.state.soundEnabled, isTrue);
    expect(notifier.state.vibrateEnabled, isTrue);
  });

  test('Toggle tersimpan setelah aplikasi dimulai ulang', () async {
    SharedPreferences.setMockInitialValues({});
    final first = CashierNotificationSettingsNotifier();
    await _waitForLoad(first);

    await first.setSoundEnabled(false);
    await first.setVibrateEnabled(false);

    final second = CashierNotificationSettingsNotifier();
    await _waitForLoad(second);

    expect(second.state.soundEnabled, isFalse);
    expect(second.state.vibrateEnabled, isFalse);
  });

  test('Suara dan Getar saling independen', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = CashierNotificationSettingsNotifier();
    await _waitForLoad(notifier);

    await notifier.setSoundEnabled(false);
    expect(notifier.state.soundEnabled, isFalse);
    expect(notifier.state.vibrateEnabled, isTrue);

    await notifier.setVibrateEnabled(false);
    expect(notifier.state.vibrateEnabled, isFalse);
    expect(notifier.state.soundEnabled, isFalse);
  });
}
