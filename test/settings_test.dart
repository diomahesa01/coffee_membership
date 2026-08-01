import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coffee_membership/features/cashier/models/cashier_settings.dart';
import 'package:coffee_membership/features/cashier/providers/cashier_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Default sesuai spesifikasi', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = CashierSettingsNotifier();
    await notifier.ensureLoaded();
    final s = notifier.state;

    expect(s.theme, CashierThemeOption.light);
    expect(s.locale, CashierLocaleOption.id);
    expect(s.menuView, CashierMenuView.grid);
    expect(s.menuSize, CashierMenuSize.medium);
    expect(s.menuColumns, 3);
    expect(s.gridAspectRatio, 0.82);
    expect(s.listTileHeight, 78.0);
    expect(s.flutterLocale.languageCode, 'id');
  });

  test('Setiap pilihan tersimpan setelah notifier baru (restart)', () async {
    SharedPreferences.setMockInitialValues({});
    final first = CashierSettingsNotifier();
    await first.ensureLoaded();

    await first.setTheme(CashierThemeOption.dark);
    await first.setLocale(CashierLocaleOption.en);
    await first.setMenuView(CashierMenuView.list);
    await first.setMenuSize(CashierMenuSize.large);
    await first.setMenuColumns(4);

    final second = CashierSettingsNotifier();
    await second.ensureLoaded();
    final s = second.state;

    expect(s.theme, CashierThemeOption.dark);
    expect(s.locale, CashierLocaleOption.en);
    expect(s.menuView, CashierMenuView.list);
    expect(s.menuSize, CashierMenuSize.large);
    expect(s.menuColumns, 4);
    expect(s.listTileHeight, 92.0);
    expect(s.flutterLocale.languageCode, 'en');
  });

  test('Jumlah kolom dibatasi antara 2 dan 4', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = CashierSettingsNotifier();
    await notifier.ensureLoaded();

    await notifier.setMenuColumns(1);
    expect(notifier.state.menuColumns, 2);

    await notifier.setMenuColumns(9);
    expect(notifier.state.menuColumns, 4);
  });

  test('Rasio kartu dan tinggi list mengikuti ukuran', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = CashierSettingsNotifier();
    await notifier.ensureLoaded();

    await notifier.setMenuSize(CashierMenuSize.small);
    expect(notifier.state.gridAspectRatio, 1.05);
    expect(notifier.state.listTileHeight, 64.0);

    await notifier.setMenuSize(CashierMenuSize.medium);
    expect(notifier.state.gridAspectRatio, 0.82);
    expect(notifier.state.listTileHeight, 78.0);

    await notifier.setMenuSize(CashierMenuSize.large);
    expect(notifier.state.gridAspectRatio, 0.66);
    expect(notifier.state.listTileHeight, 92.0);
  });

  test('Locale dipetakan ke Flutter Locale yang benar', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = CashierSettingsNotifier();
    await notifier.ensureLoaded();

    await notifier.setLocale(CashierLocaleOption.en);
    expect(notifier.state.flutterLocale.languageCode, 'en');

    await notifier.setLocale(CashierLocaleOption.id);
    expect(notifier.state.flutterLocale.languageCode, 'id');
  });

  test('Copy mempertahankan seluruh nilai', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = CashierSettingsNotifier();
    await notifier.ensureLoaded();

    final original = notifier.state;
    final copy = original.copyWith();

    expect(copy.theme, original.theme);
    expect(copy.locale, original.locale);
    expect(copy.menuView, original.menuView);
    expect(copy.menuSize, original.menuSize);
    expect(copy.menuColumns, original.menuColumns);

    final changed = original.copyWith(
      theme: CashierThemeOption.dark,
      menuColumns: 4,
    );
    expect(changed.theme, CashierThemeOption.dark);
    expect(changed.menuColumns, 4);
    expect(changed.locale, original.locale);
    expect(changed.menuView, original.menuView);
  });
}
