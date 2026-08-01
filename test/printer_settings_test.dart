import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coffee_membership/features/cashier/models/cashier_printer.dart';
import 'package:coffee_membership/features/cashier/services/cashier_printer_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('flutter_bluetooth_serial/methods'),
      (call) async => null,
    );
  });

  test('Default kosong: tidak ada printer tersimpan dan tidak ada default',
      () async {
    SharedPreferences.setMockInitialValues({});
    final service = CashierPrinterService();

    expect(await service.loadSavedPrinters(), isEmpty);
    expect(await service.loadDefaultPrinter(), isNull);
  });

  test('Menyimpan default printer juga menambah ke daftar tersimpan',
      () async {
    SharedPreferences.setMockInitialValues({});
    final service = CashierPrinterService();
    const printer = CashierPrinter(name: 'Printer A', address: 'AA:BB:CC:DD:EE:FF');

    await service.saveDefaultPrinter(printer);

    final defaultPrinter = await service.loadDefaultPrinter();
    expect(defaultPrinter, isNotNull);
    expect(defaultPrinter!.name, 'Printer A');
    expect(defaultPrinter.address, 'AA:BB:CC:DD:EE:FF');

    final saved = await service.loadSavedPrinters();
    expect(saved, hasLength(1));
    expect(saved.first.address, 'AA:BB:CC:DD:EE:FF');
  });

  test('Menyimpan printer yang sama tidak membuat duplikat', () async {
    SharedPreferences.setMockInitialValues({});
    final service = CashierPrinterService();
    const printer = CashierPrinter(name: 'Printer A', address: 'AA:BB:CC:DD:EE:FF');

    await service.saveDefaultPrinter(printer);
    await service.saveDefaultPrinter(printer);

    final saved = await service.loadSavedPrinters();
    expect(saved, hasLength(1));
  });

  test('Data printer tetap tersimpan saat service dibuat baru (restart)',
      () async {
    SharedPreferences.setMockInitialValues({});
    final first = CashierPrinterService();
    await first.saveDefaultPrinter(
        const CashierPrinter(name: 'Printer B', address: '11:22:33:44:55:66'));
    await first.saveDefaultPrinter(
        const CashierPrinter(name: 'Printer C', address: '77:88:99:AA:BB:CC'));

    final second = CashierPrinterService();
    final defaultPrinter = await second.loadDefaultPrinter();
    expect(defaultPrinter!.name, 'Printer C');
    expect((await second.loadSavedPrinters()), hasLength(2));
  });

  test('Menghapus default tidak menghapus daftar tersimpan', () async {
    SharedPreferences.setMockInitialValues({});
    final service = CashierPrinterService();
    await service.saveDefaultPrinter(
        const CashierPrinter(name: 'Printer D', address: '00:11:22:33:44:55'));

    await service.clearDefaultPrinter();

    expect(await service.loadDefaultPrinter(), isNull);
    expect(await service.loadSavedPrinters(), hasLength(1));
  });
}
