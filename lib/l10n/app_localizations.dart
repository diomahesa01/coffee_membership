import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Lokalisasi manual aplikasi kasir (Indonesia/English).
///
/// Tambahkan getter baru di sini untuk teks yang ingin diterjemahkan,
/// lalu lengkapi nilai [AppLocalizationsId] dan [AppLocalizationsEn].
class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('id'),
    Locale('en'),
  ];

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  bool get isEn => locale.languageCode == 'en';

  // ==================== DASHBOARD / HOME ====================

  String get searchMenu => isEn ? 'Search menu...' : 'Cari menu...';
  String get allCategories => isEn ? 'All Categories' : 'Semua Kategori';
  String get menuNotFound => isEn ? 'Menu not found' : 'Menu tidak ditemukan';
  String get tryAnotherKeyword =>
      isEn ? 'Try another keyword' : 'Coba kata kunci lain';
  String get noMenuYet => isEn ? 'No menu yet' : 'Belum ada menu';
  String get noOrdersYet => isEn ? 'No orders yet' : 'Belum ada pesanan';
  String get payment => isEn ? 'Payment' : 'Pembayaran';
  String get pay => isEn ? 'Pay' : 'Bayar';
  String get hold => isEn ? 'Hold' : 'Hold';
  String get takeaway => isEn ? 'Takeaway' : 'Takeaway';
  String get unavailable => isEn ? 'Unavailable' : 'Tidak Tersedia';
  String table(String number) => isEn ? 'Table $number' : 'Meja $number';
  String itemCount(int count) =>
      isEn ? '$count Item${count == 1 ? '' : 's'}' : '$count Item';
  String productUnavailable(String name) => isEn
      ? '$name is currently unavailable.'
      : '$name sedang tidak tersedia.';

  // ==================== SIDEBAR ====================

  String get home => isEn ? 'Home' : 'Home';
  String get inputMenu => isEn ? 'Menu Input' : 'Input Menu';
  String get history => isEn ? 'History' : 'Riwayat';
  String get recap => isEn ? 'Recap' : 'Rekapitulasi';
  String get notifications => isEn ? 'Notifications' : 'Notifikasi';
  String get invoiceSettings =>
      isEn ? 'Invoice Settings' : 'Pengaturan Invoice';
  String get printer => isEn ? 'Printer' : 'Printer';
  String get shift => isEn ? 'SHIFT' : 'SHIFT';
  String get openShift => isEn ? 'Open Shift' : 'Buka Shift';
  String get closeShift => isEn ? 'Close Shift' : 'Tutup Shift';
  String get shiftHistory => isEn ? 'Shift History' : 'Riwayat Shift';
  String get profile => isEn ? 'Profile' : 'Profil';
  String get logout => isEn ? 'Logout' : 'Logout';
  String get settings => isEn ? 'Settings' : 'Pengaturan';
  String get cashierAppSettings =>
      isEn ? 'Cashier app preferences' : 'Preferensi aplikasi kasir';

  // ==================== HALAMAN PENGATURAN ====================

  String get displaySection => isEn ? 'DISPLAY' : 'TAMPILAN';
  String get languageSection => isEn ? 'LANGUAGE' : 'BAHASA';
  String get menuSection => isEn ? 'MENU' : 'MENU';
  String get themeApp => isEn ? 'App Theme' : 'Tema Aplikasi';
  String get lightMode => isEn ? 'Light Mode' : 'Mode Terang';
  String get darkMode => isEn ? 'Dark Mode' : 'Mode Gelap';
  String get language => isEn ? 'Language' : 'Bahasa';
  String get indonesia => isEn ? 'Indonesia' : 'Indonesia';
  String get english => isEn ? 'English' : 'English';
  String get menuView => isEn ? 'Menu View' : 'Tampilan Menu';
  String get menuGrid => isEn ? 'Grid' : 'Grid';
  String get menuList => isEn ? 'List' : 'List';
  String get cardSize => isEn ? 'Card Size' : 'Ukuran Kartu';
  String get sizeSmall => isEn ? 'Small' : 'Kecil';
  String get sizeMedium => isEn ? 'Medium' : 'Sedang';
  String get sizeLarge => isEn ? 'Large' : 'Besar';
  String get columnCount => isEn ? 'Number of Columns' : 'Jumlah Kolom';
  String columnCountN(int n) => isEn ? '$n Columns' : '$n Kolom';
  String get gridOnlyNote =>
      isEn ? 'Only applies to Grid view' : 'Hanya berlaku untuk tampilan Grid';
  String get lightModeDesc =>
      isEn ? 'Bright and warm display' : 'Tampilan terang dan hangat';
  String get darkModeDesc =>
      isEn ? 'Easy on the eyes at night' : 'Nyaman di mata saat malam';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'id' || locale.languageCode == 'en';

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
