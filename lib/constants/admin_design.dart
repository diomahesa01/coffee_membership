import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminStyle {
  AdminStyle._();

  static const Color primary = Color(0xFF04383F);
  static const Color ink = Color(0xFF1B3A2D);
  static const Color accent = Color(0xFFC9967A);
  static const Color bg = Color(0xFFF5F5F5);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF8E8E93);
  static const Color warmMuted = Color(0xFF9B8E85);
  static const Color error = Color(0xFFE74C3C);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF42A5F5);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color darkText = Color(0xFF1A0A00);

  static const double pagePadding = 20.0;
  static const double cardRadius = 16.0;
  static const double buttonRadius = 14.0;
  static const double inputRadius = 12.0;
  static const double smallRadius = 10.0;

  static TextStyle heading(String size) {
    switch (size) {
      case 'lg':
        return GoogleFonts.montserrat(
          fontWeight: FontWeight.w800,
          fontSize: 18,
          color: darkText,
        );
      case 'md':
        return GoogleFonts.montserrat(
          fontWeight: FontWeight.w700,
          fontSize: 16,
          color: darkText,
        );
      case 'sm':
        return GoogleFonts.montserrat(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: darkText,
        );
      default:
        return GoogleFonts.montserrat(
          fontWeight: FontWeight.w700,
          fontSize: 16,
          color: darkText,
        );
    }
  }

  static TextStyle body(double size) {
    return GoogleFonts.poppins(
      fontWeight: FontWeight.w400,
      fontSize: size,
      color: textSecondary,
    );
  }

  static TextStyle label({
    double size = 12,
    FontWeight weight = FontWeight.w500,
    Color? color,
  }) {
    return GoogleFonts.poppins(
      fontWeight: weight,
      fontSize: size,
      color: color ?? muted,
    );
  }

  static TextStyle value({
    double size = 22,
    FontWeight weight = FontWeight.w900,
    Color? color,
  }) {
    return GoogleFonts.montserrat(
      fontWeight: weight,
      fontSize: size,
      color: color ?? darkText,
    );
  }

  static BoxDecoration card({
    Color? color,
    double? radius,
    List<BoxShadow>? shadow,
  }) {
    return BoxDecoration(
      color: color ?? cardBg,
      borderRadius: BorderRadius.circular(radius ?? cardRadius),
      border: Border.all(color: divider.withValues(alpha: 0.5)),
    );
  }

  static BoxDecoration iconBg({
    required Color color,
    double? radius,
  }) {
    return BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(radius ?? smallRadius),
    );
  }

  static EdgeInsets pagePaddingAll = EdgeInsets.symmetric(
    horizontal: pagePadding,
    vertical: 16,
  );

  static Widget emptyState({
    required IconData icon,
    required String title,
    String? subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: muted.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: muted, size: 48),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: heading('md'),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: body(13),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(actionLabel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(buttonRadius),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Widget errorState({
    required String message,
    VoidCallback? onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                color: error.withValues(alpha: 0.7),
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Gagal Memuat Data',
              style: heading('md'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: body(13),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(buttonRadius),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Widget loadingState([String? message]) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: primary),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(message, style: body(13)),
          ],
        ],
      ),
    );
  }

  static Widget statCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: iconBg(color: color),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: AdminStyle.value(),
          ),
          const SizedBox(height: 2),
          Text(label, style: body(12)),
        ],
      ),
    );
  }

  static Widget headerCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, ink],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(smallRadius),
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
