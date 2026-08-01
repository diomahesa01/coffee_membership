import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cashier_settings.dart';

class CashierSettingsService {
  static const String kSettingsKey = 'cashier_settings';

  Future<CashierSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(kSettingsKey);
      if (raw == null || raw.isEmpty) {
        return CashierSettings.defaults();
      }
      return CashierSettings.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return CashierSettings.defaults();
    }
  }

  Future<void> save(CashierSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kSettingsKey, jsonEncode(settings.toJson()));
    } catch (_) {}
  }
}
