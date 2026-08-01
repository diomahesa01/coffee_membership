import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coffee_membership/features/cashier/models/cashier_invoice_settings.dart';
import 'package:coffee_membership/features/cashier/models/transaction_model.dart';
import 'package:coffee_membership/features/cashier/providers/cashier_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Default sesuai spesifikasi', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = CashierInvoiceSettingsNotifier();
    await notifier.ensureLoaded();
    final s = notifier.state;

    expect(s.shopName, 'Coffee Shop');
    expect(s.shopAddress, 'Jl. Ahmad Yani No. 20\nPayakumbuh');
    expect(s.wifiPassword, 'kopisantai123');
    expect(s.instagram, '@coffeeshop');
    expect(s.footer, 'Terima kasih telah berkunjung ☕️');
    expect(s.showLogo, isTrue);
    expect(s.showTableNumber, isTrue);
    expect(s.showCustomerName, isTrue);
    expect(s.showCashierName, isTrue);
    expect(s.showPaymentMethod, isTrue);
    expect(s.showQrCode, isTrue);
  });

  test('Pengaturan tersimpan setelah service dibuat baru (restart)', () async {
    SharedPreferences.setMockInitialValues({});
    final first = CashierInvoiceSettingsNotifier();
    await first.ensureLoaded();

    await first.updateInfo(
      shopName: 'Kopi Santai',
      shopAddress: 'Jl. Merdeka No. 5',
      wifiPassword: 'rahasia123',
      instagram: '@kopisantai',
      footer: 'Sampai jumpa kembali.',
    );
    await first.setShowLogo(false);
    await first.setShowQrCode(false);
    await first.save();

    final second = CashierInvoiceSettingsNotifier();
    await second.ensureLoaded();
    final s = second.state;

    expect(s.shopName, 'Kopi Santai');
    expect(s.shopAddress, 'Jl. Merdeka No. 5');
    expect(s.wifiPassword, 'rahasia123');
    expect(s.instagram, '@kopisantai');
    expect(s.footer, 'Sampai jumpa kembali.');
    expect(s.showLogo, isFalse);
    expect(s.showQrCode, isFalse);
    expect(s.showTableNumber, isTrue);
  });

  test('Toggle langsung tersimpan tanpa menekan Simpan', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = CashierInvoiceSettingsNotifier();
    await notifier.ensureLoaded();

    await notifier.setShowCustomerName(false);
    await notifier.setShowPaymentMethod(false);

    final fresh = CashierInvoiceSettingsNotifier();
    await fresh.ensureLoaded();
    expect(fresh.state.showCustomerName, isFalse);
    expect(fresh.state.showPaymentMethod, isFalse);
  });

  test('Reset ke Default mengembalikan semua nilai awal', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = CashierInvoiceSettingsNotifier();
    await notifier.ensureLoaded();

    await notifier.updateInfo(shopName: 'Nama Baru', footer: 'Pesan baru');
    await notifier.setShowLogo(false);
    await notifier.setShowCashierName(false);
    await notifier.reset();

    final s = notifier.state;
    expect(s.shopName, 'Coffee Shop');
    expect(s.footer, 'Terima kasih telah berkunjung ☕️');
    expect(s.showLogo, isTrue);
    expect(s.showCashierName, isTrue);
    expect(s.showQrCode, isTrue);

    final fresh = CashierInvoiceSettingsNotifier();
    await fresh.ensureLoaded();
    expect(fresh.state.shopName, 'Coffee Shop');
    expect(fresh.state.showLogo, isTrue);
  });

  test('printableFooter membuang emoji agar aman dicetak', () {
    final settings = CashierInvoiceSettings.defaults();
    expect(settings.printableFooter, 'Terima kasih telah berkunjung');
  });

  test('qrPayload berisi Order ID transaksi', () {
    final settings = CashierInvoiceSettings.defaults();
    final tx = CashierTransaction(
      id: 'x',
      invoice: 'legacy',
      orderId: 'INV-20260731-0001',
      items: const [],
      subtotal: 0,
      grandTotal: 0,
      paymentMethod: 'Tunai',
      status: 'completed',
      createdAt: DateTime(2026, 7, 31),
    );
    expect(settings.qrPayload(tx), 'INV-20260731-0001');
  });
}
