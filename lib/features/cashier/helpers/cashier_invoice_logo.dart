import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Logo default Coffee Shop yang dibuat otomatis saat runtime
/// (tidak memerlukan file asset).
class CashierInvoiceLogo {
  static Future<Uint8List>? _cached;

  static Future<Uint8List> pngBytes() =>
      _cached ??= _generate();

  static Future<Uint8List> _generate() async {
    const size = 256.0;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    final background = Paint()..color = const Color(0xFF2C1810);
    final radius = ui.RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size, size),
      const Radius.circular(56),
    );
    canvas.drawRRect(radius, background);

    const icon = Icons.local_cafe_rounded;
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 130,
          color: const Color(0xFFD4A04A),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset((size - painter.width) / 2, 54));

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }
}
