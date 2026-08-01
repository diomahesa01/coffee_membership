import 'package:flutter/material.dart';

class AppTheme {
  /// Theme terang — netral, identik dengan theme bawaan aplikasi
  /// agar tidak mengubah tampilan layar member/admin.
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.brown,
        brightness: Brightness.light,
      ),
    );
  }

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.brown,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF1E130C),
      cardColor: const Color(0xFF2A1A12),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF2A1A12),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xFF1E130C),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Warna konsisten aplikasi kasir yang mengikuti tema aktif.
extension CashierThemeX on BuildContext {
  bool get isCashierDark =>
      Theme.of(this).brightness == Brightness.dark;

  Color get cashierBackground =>
      isCashierDark ? const Color(0xFF1E130C) : const Color(0xFFFDF6EE);

  Color get cashierCard =>
      isCashierDark ? const Color(0xFF2A1A12) : Colors.white;

  Color get cashierCardAlt =>
      isCashierDark ? const Color(0xFF241610) : const Color(0xFFFDF6EE);

  Color get cashierText =>
      isCashierDark ? const Color(0xFFF3E9DF) : const Color(0xFF3E2723);

  Color get cashierMuted =>
      isCashierDark
          ? const Color(0xFFB8A79A)
          : const Color(0xFF3E2723).withValues(alpha: 0.55);

  Color get cashierFaint =>
      isCashierDark
          ? const Color(0xFF8A7668)
          : const Color(0xFF3E2723).withValues(alpha: 0.35);

  Color get cashierDivider =>
      isCashierDark
          ? const Color(0xFF3E2723)
          : const Color(0xFF3E2723).withValues(alpha: 0.12);

  Color get cashierField =>
      isCashierDark ? const Color(0xFF241610) : const Color(0xFFFDF6EE);
}
