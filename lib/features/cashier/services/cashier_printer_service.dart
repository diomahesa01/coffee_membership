import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cashier_printer.dart';
import '../models/transaction_model.dart';
import 'cashier_thermal_receipt.dart';
import 'cashier_invoice_settings_service.dart';

class CashierPrinterService {
  static const String kSavedListKey = 'printer_saved_list';
  static const String kDefaultNameKey = 'printer_default_name';
  static const String kDefaultAddressKey = 'printer_default_address';

  static const Duration scanTimeout = Duration(seconds: 15);

  final FlutterBluetoothSerial _bt = FlutterBluetoothSerial.instance;

  CashierPrinterService() {
    _bt.setPairingRequestHandler((request) async {
      switch (request.pairingVariant) {
        case PairingVariant.Pin:
        case PairingVariant.Pin16Digits:
          return '0000';
        case PairingVariant.Consent:
        case PairingVariant.PasskeyConfirmation:
          return true;
        default:
          return null;
      }
    });
  }

  // ==================== PERMISSION & BLUETOOTH STATE ====================

  Future<bool> requestBluetoothPermissions() async {
    if (!Platform.isAndroid) return false;
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      final permissions = <Permission>[
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
      ];
      if (info.version.sdkInt < 31) {
        permissions.add(Permission.location);
      }
      final results = await permissions.request();
      return results.values.every((status) => status.isGranted);
    } catch (_) {
      return false;
    }
  }

  Future<bool> isBluetoothOn() async {
    try {
      final state = await _bt.state;
      return state == BluetoothState.STATE_ON;
    } catch (_) {
      return false;
    }
  }

  Future<bool> enableBluetooth() async {
    try {
      final enabled = await _bt.requestEnable();
      return enabled == true;
    } catch (_) {
      return false;
    }
  }

  Stream<BluetoothState> watchBluetoothState() => _bt.onStateChanged();

  // ==================== SCAN ====================

  Future<List<CashierPrinter>> scanPrinters() async {
    final found = <String, CashierPrinter>{};
    final completer = Completer<List<CashierPrinter>>();

    final subscription = _bt.startDiscovery().listen((result) {
      final device = result.device;
      if (device.name != null && device.name!.trim().isNotEmpty) {
        found[device.address] = CashierPrinter(
          name: device.name!,
          address: device.address,
        );
      }
    });

    subscription.onDone(() => completer.complete(found.values.toList()));
    subscription.onError(
        (Object e) => completer.completeError(e));

    final timeout = Timer(scanTimeout, () {
      if (!completer.isCompleted) completer.complete(found.values.toList());
    });

    try {
      return await completer.future;
    } finally {
      timeout.cancel();
      await subscription.cancel();
      await _bt.cancelDiscovery();
    }
  }

  // ==================== CONNECTION ====================

  Future<BluetoothConnection?> connect(CashierPrinter printer) async {
    final connection = await BluetoothConnection.toAddress(printer.address);
    return connection;
  }

  Future<void> sendBytes(
      BluetoothConnection connection, List<int> bytes) async {
    connection.output.add(Uint8List.fromList(bytes));
    await connection.output.allSent;
  }

  // ==================== PERSISTENCE ====================

  Future<List<CashierPrinter>> loadSavedPrinters() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(kSavedListKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as List;
      return decoded
          .map((e) => CashierPrinter.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<CashierPrinter?> loadDefaultPrinter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString(kDefaultNameKey);
      final address = prefs.getString(kDefaultAddressKey);
      if (name == null || address == null) return null;
      return CashierPrinter(name: name, address: address);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDefaultPrinter(CashierPrinter printer) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kDefaultNameKey, printer.name);
      await prefs.setString(kDefaultAddressKey, printer.address);

      final saved = await loadSavedPrinters();
      if (!saved.any((p) => p.address == printer.address)) {
        await prefs.setString(
          kSavedListKey,
          jsonEncode(
            [...saved, printer].map((p) => p.toJson()).toList(),
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> clearDefaultPrinter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(kDefaultNameKey);
      await prefs.remove(kDefaultAddressKey);
    } catch (_) {}
  }

  // ==================== PRINTING ====================

  Future<List<int>> buildTestReceipt() async {
    final settings = await CashierInvoiceSettingsService().load();
    return CashierThermalReceipt.buildTestReceipt(settings);
  }

  Future<List<int>> buildInvoiceReceipt(CashierTransaction tx) async {
    final settings = await CashierInvoiceSettingsService().load();
    return CashierThermalReceipt.buildInvoiceReceipt(tx, settings);
  }
}
