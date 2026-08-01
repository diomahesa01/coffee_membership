import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/transaction_model.dart';
import '../models/cashier_invoice_settings.dart';
import 'cashier_invoice_logo.dart';

class CashierInvoiceHelper {
  static Future<void> printInvoice(
    CashierTransaction tx,
    CashierInvoiceSettings settings,
  ) async {
    final pdf = await buildPdf(tx, settings);
    await Printing.layoutPdf(
      onLayout: (_) => pdf,
      name: 'Invoice_${tx.displayId}',
    );
  }

  static Future<void> previewInvoice(
    CashierTransaction tx,
    CashierInvoiceSettings settings,
  ) async {
    final pdf = await buildPdf(tx, settings);
    await Printing.sharePdf(
      bytes: pdf,
      filename: 'Invoice_${tx.displayId}.pdf',
    );
  }

  static Future<Uint8List> buildPdf(
    CashierTransaction tx,
    CashierInvoiceSettings settings,
  ) async {
    final doc = pw.Document();
    final format = DateFormat('dd/MM/yyyy HH:mm');
    final currency = NumberFormat('#,###', 'id_ID');

    final logoPng = settings.showLogo
        ? await CashierInvoiceLogo.pngBytes()
        : null;
    final qrPng = settings.showQrCode
        ? await _qrBytes(settings.qrPayload(tx))
        : null;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(16),
        build: (ctx) => [
          if (settings.showLogo) ...[
            pw.Center(
              child: pw.Image(
                pw.MemoryImage(logoPng!),
                height: 72,
              ),
            ),
            pw.SizedBox(height: 4),
          ],
          pw.Center(
            child: pw.Text(
              settings.shopName,
              style: pw.Theme.of(ctx).header0,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            settings.shopAddress,
            textAlign: pw.TextAlign.center,
          ),
          if (settings.wifiPassword.trim().isNotEmpty)
            pw.Text(
              'WiFi: ${settings.wifiPassword.trim()}',
              textAlign: pw.TextAlign.center,
            ),
          if (settings.instagram.trim().isNotEmpty)
            pw.Text(
              settings.instagram.trim(),
              textAlign: pw.TextAlign.center,
            ),
          pw.Divider(),
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Text(
              'ORDER ID',
              style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
            ),
          ),
          pw.Center(
            child: pw.Text(
              tx.displayId,
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(format.format(tx.createdAt)),
          if (settings.showCashierName && tx.cashierName != null)
            pw.Text('Kasir: ${tx.cashierName}'),
          if (settings.showCustomerName && tx.customerName != null)
            pw.Text('Customer: ${tx.customerName}'),
          if (settings.showTableNumber &&
              tx.tableNumber != null &&
              tx.orderType != 'takeaway')
            pw.Text('Meja: ${tx.tableNumber}'),
          if (tx.orderType == 'takeaway')
            pw.Text(
              'TAKEAWAY',
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.orange800,
              ),
            ),
          pw.SizedBox(height: 8),
          pw.Divider(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Item',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('Qty',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('Subtotal',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          ),
          pw.Divider(thickness: 0.5),
          ...tx.items.map((item) => pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(item.nama),
                          pw.Text(
                            currency.format(item.harga),
                            style: pw.TextStyle(
                              fontSize: 8,
                              color: PdfColors.grey600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.Text('${item.quantity}'),
                    pw.Text(currency.format(item.subtotal)),
                  ],
                ),
              )),
          pw.Divider(),
          _totalRow('Subtotal', currency.format(tx.subtotal)),
          pw.Text(
            '${tx.itemCount} Produk',
            style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
          if (tx.discount != null && tx.discount! > 0)
            _totalRow('Diskon', '-${currency.format(tx.discount!)}'),
          _totalRow('Total', currency.format(tx.grandTotal), bold: true),
          pw.SizedBox(height: 8),
          pw.Divider(),
          if (settings.showPaymentMethod) ...[
            pw.Text('Pembayaran: ${tx.paymentMethod}'),
            if (tx.amountReceived != null) ...[
              pw.SizedBox(height: 2),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Tunai'),
                  pw.Text(currency.format(tx.amountReceived)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Kembalian'),
                  pw.Text(currency.format(tx.changeAmount ?? 0)),
                ],
              ),
            ],
            pw.SizedBox(height: 4),
          ],
          if (tx.status == 'refunded') ...[
            pw.Text(
              'STATUS: DIREFUND',
              style: pw.TextStyle(
                color: PdfColors.red700,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              'Total Refund: ${currency.format(tx.totalRefunded)}',
              style: pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Alasan: ${tx.refundReason ?? "-"}',
              style: pw.TextStyle(fontSize: 9),
            ),
            if (tx.refundedAt != null)
              pw.Text(
                'Tgl Refund: ${format.format(tx.refundedAt!)}',
                style: pw.TextStyle(fontSize: 9),
              ),
          ] else if (tx.status == 'partially_refunded') ...[
            pw.Text(
              'STATUS: DIREFUND SEBAGIAN',
              style: pw.TextStyle(
                color: PdfColors.orange700,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              'Total Refund: ${currency.format(tx.totalRefunded)}',
              style: pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Sisa Tagihan: ${currency.format(tx.remainingAmount)}',
              style: pw.TextStyle(fontSize: 9),
            ),
          ] else
            pw.Text(
              'STATUS: LUNAS',
              style: pw.TextStyle(
                color: PdfColors.green700,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          pw.SizedBox(height: 16),
          pw.Text(
            settings.printableFooter,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 9),
          ),
          if (settings.showQrCode) ...[
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Image(
                pw.MemoryImage(qrPng!),
                height: 96,
              ),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static Future<Uint8List> _qrBytes(String payload) async {
    final painter = QrPainter(
      data: payload,
      version: QrVersions.auto,
      gapless: true,
      errorCorrectionLevel: QrErrorCorrectLevel.M,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: Color.fromRGBO(0, 0, 0, 1),
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: Color.fromRGBO(0, 0, 0, 1),
      ),
    );
    final byteData = await painter.toImageData(480);
    return byteData!.buffer.asUint8List();
  }

  static pw.Widget _totalRow(String label, String value,
      {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(value,
              style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              )),
        ],
      ),
    );
  }
}
