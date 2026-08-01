import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cashier_invoice_settings.dart';

class CashierInvoiceSettingsService {
  static const String kSettingsKey = 'invoice_settings';

  Future<CashierInvoiceSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(kSettingsKey);
      if (raw == null || raw.isEmpty) {
        return CashierInvoiceSettings.defaults();
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return CashierInvoiceSettings.fromJson(decoded);
    } catch (_) {
      return CashierInvoiceSettings.defaults();
    }
  }

  Future<void> save(CashierInvoiceSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kSettingsKey, jsonEncode(settings.toJson()));
    } catch (_) {}
  }
}
