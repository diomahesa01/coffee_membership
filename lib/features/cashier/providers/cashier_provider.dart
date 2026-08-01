import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/cashier_auth_service.dart';
import '../services/product_service.dart';
import '../services/transaction_service.dart';
import '../services/discount_service.dart';
import '../services/table_service.dart';
import '../services/hold_order_service.dart';
import '../services/shift_service.dart';
import '../services/cashier_notification_feedback.dart';
import '../services/cashier_printer_service.dart';
import '../services/cashier_invoice_settings_service.dart';
import '../services/cashier_settings_service.dart';
import '../models/cashier_invoice_settings.dart';
import '../models/cashier_settings.dart';
import '../models/product_model.dart';
import '../models/cart_item.dart';
import '../models/shift_model.dart';
import '../models/transaction_model.dart';
import '../models/cashier_notification_settings.dart';
import '../models/cashier_printer.dart';

final cashierAuthProvider = Provider<CashierAuthService>((ref) {
  return CashierAuthService();
});

final cashierProductProvider = Provider<CashierProductService>((ref) {
  return CashierProductService();
});

final cashierTransactionProvider = Provider<CashierTransactionService>((ref) {
  return CashierTransactionService();
});

const String kNotifSettingSound = 'notif_setting_sound';
const String kNotifSettingVibrate = 'notif_setting_vibrate';

final cashierNotificationSettingsProvider =
    StateNotifierProvider<CashierNotificationSettingsNotifier,
        CashierNotificationSettings>((ref) {
  return CashierNotificationSettingsNotifier();
});

final cashierNotificationFeedbackProvider =
    Provider<CashierNotificationFeedback>((ref) {
  return CashierNotificationFeedback(
    settings: ref.watch(cashierNotificationSettingsProvider),
  );
});

class CashierNotificationSettingsNotifier
    extends StateNotifier<CashierNotificationSettings> {
  Future<void>? _loading;

  CashierNotificationSettingsNotifier()
      : super(CashierNotificationSettings.defaults()) {
    _loading = _load();
  }

  Future<void> ensureLoaded() => _loading ?? Future.value();

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = state.copyWith(
        soundEnabled: prefs.getBool(kNotifSettingSound) ?? true,
        vibrateEnabled: prefs.getBool(kNotifSettingVibrate) ?? true,
      );
    } catch (_) {}
  }

  Future<void> setSoundEnabled(bool value) async {
    await _loading;
    state = state.copyWith(soundEnabled: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kNotifSettingSound, value);
    } catch (_) {}
  }

  Future<void> setVibrateEnabled(bool value) async {
    await _loading;
    state = state.copyWith(vibrateEnabled: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kNotifSettingVibrate, value);
    } catch (_) {}
  }
}

final cashierInvoiceSettingsProvider =
    StateNotifierProvider<CashierInvoiceSettingsNotifier,
        CashierInvoiceSettings>((ref) {
  return CashierInvoiceSettingsNotifier();
});

class CashierInvoiceSettingsNotifier
    extends StateNotifier<CashierInvoiceSettings> {
  final CashierInvoiceSettingsService _service = CashierInvoiceSettingsService();
  Future<void>? _loading;

  CashierInvoiceSettingsNotifier()
      : super(CashierInvoiceSettings.defaults()) {
    _loading = _load();
  }

  Future<void> ensureLoaded() => _loading ?? Future.value();

  Future<void> _load() async {
    try {
      state = await _service.load();
    } catch (_) {}
  }

  Future<void> _persist() async {
    try {
      await _service.save(state);
    } catch (_) {}
  }

  /// Update teks (hanya state, belum disimpan sampai [save] dipanggil).
  Future<void> updateInfo({
    String? shopName,
    String? shopAddress,
    String? wifiPassword,
    String? instagram,
    String? footer,
  }) async {
    await _loading;
    state = state.copyWith(
      shopName: shopName,
      shopAddress: shopAddress,
      wifiPassword: wifiPassword,
      instagram: instagram,
      footer: footer,
    );
  }

  Future<void> setShowLogo(bool value) async {
    await _loading;
    state = state.copyWith(showLogo: value);
    await _persist();
  }

  Future<void> setShowTableNumber(bool value) async {
    await _loading;
    state = state.copyWith(showTableNumber: value);
    await _persist();
  }

  Future<void> setShowCustomerName(bool value) async {
    await _loading;
    state = state.copyWith(showCustomerName: value);
    await _persist();
  }

  Future<void> setShowCashierName(bool value) async {
    await _loading;
    state = state.copyWith(showCashierName: value);
    await _persist();
  }

  Future<void> setShowPaymentMethod(bool value) async {
    await _loading;
    state = state.copyWith(showPaymentMethod: value);
    await _persist();
  }

  Future<void> setShowQrCode(bool value) async {
    await _loading;
    state = state.copyWith(showQrCode: value);
    await _persist();
  }

  Future<void> save() async {
    await _loading;
    await _persist();
  }

  Future<void> reset() async {
    await _loading;
    state = CashierInvoiceSettings.defaults();
    await _persist();
  }
}

final cashierSettingsProvider =
    StateNotifierProvider<CashierSettingsNotifier, CashierSettings>((ref) {
  return CashierSettingsNotifier();
});

class CashierSettingsNotifier extends StateNotifier<CashierSettings> {
  final CashierSettingsService _service = CashierSettingsService();
  Future<void>? _loading;

  CashierSettingsNotifier() : super(CashierSettings.defaults()) {
    _loading = _load();
  }

  Future<void> ensureLoaded() => _loading ?? Future.value();

  Future<void> _load() async {
    try {
      state = await _service.load();
    } catch (_) {}
  }

  Future<void> _persist() async {
    try {
      await _service.save(state);
    } catch (_) {}
  }

  Future<void> setTheme(CashierThemeOption value) async {
    await _loading;
    state = state.copyWith(theme: value);
    await _persist();
  }

  Future<void> setLocale(CashierLocaleOption value) async {
    await _loading;
    state = state.copyWith(locale: value);
    await _persist();
  }

  Future<void> setMenuView(CashierMenuView value) async {
    await _loading;
    state = state.copyWith(menuView: value);
    await _persist();
  }

  Future<void> setMenuSize(CashierMenuSize value) async {
    await _loading;
    state = state.copyWith(menuSize: value);
    await _persist();
  }

  Future<void> setMenuColumns(int value) async {
    await _loading;
    state = state.copyWith(menuColumns: value.clamp(2, 4));
    await _persist();
  }
}

final cashierPrinterServiceProvider = Provider<CashierPrinterService>((ref) {
  return CashierPrinterService();
});

final cashierPrinterProvider =
    StateNotifierProvider<CashierPrinterNotifier, CashierPrinterState>((ref) {
  return CashierPrinterNotifier(ref.read(cashierPrinterServiceProvider));
});

class CashierPrinterNotifier extends StateNotifier<CashierPrinterState> {
  final CashierPrinterService _service;

  BluetoothConnection? _connection;
  StreamSubscription<BluetoothState>? _btSub;
  StreamSubscription<Uint8List>? _inputSub;

  CashierPrinterNotifier(this._service)
      : super(const CashierPrinterState()) {
    _btSub = _service.watchBluetoothState().listen(_onBluetoothStateChanged);
  }

  void _onBluetoothStateChanged(BluetoothState btState) {
    if (btState.isEnabled) {
      state = state.copyWith(bluetoothOn: true);
    } else {
      _teardownConnection();
      state = state.copyWith(
        status: CashierPrinterStatus.disconnected,
        printer: null,
        message: 'Koneksi printer terputus.',
        bluetoothOn: false,
      );
    }
  }

  Future<bool> tryReconnect() async {
    final printer = await _service.loadDefaultPrinter();
    if (printer == null) return false;
    if (!await _service.isBluetoothOn()) return false;
    if (!await _service.requestBluetoothPermissions()) return false;
    return connect(printer);
  }

  Future<bool> connect(CashierPrinter printer) async {
    _teardownConnection();
    state = state.copyWith(
      status: CashierPrinterStatus.connecting,
      printer: printer,
      message: null,
    );

    try {
      final connection = await _service.connect(printer);
      if (connection == null) {
        throw StateError('Gagal terhubung ke printer.');
      }
      _connection = connection;
      final input = connection.input;
      if (input != null) {
        _inputSub = input.listen((_) {});
        _inputSub!.onDone(_markDisconnected);
      }

      await _service.saveDefaultPrinter(printer);

      state = state.copyWith(
        status: CashierPrinterStatus.connected,
        printer: printer,
        message: null,
      );
      return true;
    } catch (_) {
      _teardownConnection();
      state = state.copyWith(
        status: CashierPrinterStatus.disconnected,
        printer: null,
        message: null,
      );
      return false;
    }
  }

  Future<void> disconnect() async {
    _teardownConnection();
    state = state.copyWith(
      status: CashierPrinterStatus.disconnected,
      printer: null,
      message: null,
    );
  }

  Future<bool> testPrint() async {
    try {
      final bytes = await _service.buildTestReceipt();
      return sendBytes(bytes);
    } catch (_) {
      return false;
    }
  }

  Future<bool> printInvoice(CashierTransaction tx) async {
    try {
      final bytes = await _service.buildInvoiceReceipt(tx);
      return sendBytes(bytes);
    } catch (_) {
      return false;
    }
  }

  Future<bool> sendBytes(List<int> bytes) async {
    final connection = _connection;
    if (connection == null || !connection.isConnected) {
      _markDisconnected();
      return false;
    }
    try {
      await _service.sendBytes(connection, bytes);
      return true;
    } catch (_) {
      _markDisconnected();
      return false;
    }
  }

  void _markDisconnected() {
    _teardownConnection();
    state = state.copyWith(
      status: CashierPrinterStatus.disconnected,
      printer: null,
      message: 'Koneksi printer terputus.',
    );
  }

  void _teardownConnection() {
    _inputSub?.cancel();
    _inputSub = null;
    final connection = _connection;
    _connection = null;
    if (connection != null) {
      try {
        connection.close();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _btSub?.cancel();
    _teardownConnection();
    super.dispose();
  }
}

final cashierShiftServiceProvider = Provider<CashierShiftService>((ref) {
  return CashierShiftService();
});

final activeShiftProvider = StateNotifierProvider<ActiveShiftNotifier, CashierShift?>((ref) {
  return ActiveShiftNotifier();
});

final cashierDiscountProvider = Provider<CashierDiscountService>((ref) {
  return CashierDiscountService();
});

final cashierTableProvider = Provider<CashierTableService>((ref) {
  return CashierTableService();
});

final holdOrderServiceProvider = Provider<HoldOrderService>((ref) {
  return HoldOrderService();
});

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.quantity);
});

final cartTotalProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.subtotal);
});

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  bool addItem(CashierProduct product) {
    if (!product.tersedia) return false;
    final index = state.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == index) CartItem(product: product, quantity: state[i].quantity + 1) else state[i],
      ];
    } else {
      state = [...state, CartItem(product: product)];
    }
    return true;
  }

  void removeItem(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    state = [
      for (final item in state)
        if (item.product.id == productId)
          CartItem(product: item.product, quantity: quantity)
        else
          item,
    ];
  }

  void clear() {
    state = [];
  }
}

class ActiveOrder {
  final String customerName;
  final String tableNumber;
  final String orderType;

  const ActiveOrder({
    required this.customerName,
    required this.tableNumber,
    this.orderType = 'dine_in',
  });
}

final activeOrderProvider =
    StateNotifierProvider<ActiveOrderNotifier, ActiveOrder?>((ref) {
  return ActiveOrderNotifier();
});

class ActiveOrderNotifier extends StateNotifier<ActiveOrder?> {
  ActiveOrderNotifier() : super(null);

  void setOrder(String customerName, String tableNumber, {String orderType = 'dine_in'}) {
    state = ActiveOrder(
      customerName: customerName,
      tableNumber: tableNumber,
      orderType: orderType,
    );
  }

  void clear() {
    state = null;
  }
}

final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final cashierSearchProvider = StateProvider<String>((ref) => '');

class ActiveShiftNotifier extends StateNotifier<CashierShift?> {
  ActiveShiftNotifier() : super(null);

  void setShift(CashierShift shift) {
    state = shift;
  }

  void clear() {
    state = null;
  }
}
