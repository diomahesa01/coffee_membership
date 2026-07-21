import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class KasirErrorMessage extends StatelessWidget {
  final String message;

  const KasirErrorMessage({super.key, required this.message});

  static const _padding = EdgeInsets.all(14);
  static final _borderRadius = BorderRadius.circular(14);
  static const _bgColor = Color(0xFFFFEBEE);
  static const _borderColor = Color(0xFFEF9A9A);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: _padding,
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: _borderRadius,
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.dmSans(color: Colors.red, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
