import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';
import 'package:image/image.dart' as img;

import '../../../utils/formatters.dart';
import '../models/cashier_invoice_settings.dart';
import '../models/transaction_model.dart';
import '../helpers/cashier_invoice_logo.dart';

class CashierThermalReceipt {
  static Future<CapabilityProfile> _profile() => CapabilityProfile.load();

  static Future<List<int>> buildTestReceipt(
      CashierInvoiceSettings settings) async {
    final profile = await _profile();
    final generator = Generator(PaperSize.mm80, profile);
    var bytes = <int>[];

    if (settings.showLogo) {
      final logo = img.decodePng(await CashierInvoiceLogo.pngBytes());
      if (logo != null) {
        bytes += generator.image(logo, align: PosAlign.center);
      }
      bytes += generator.emptyLines(1);
    }
    bytes += generator.text(settings.shopName,
        styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += generator.emptyLines(1);
    bytes += generator.text('TEST PRINT',
        styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += generator.hr();
    bytes += generator.text(
        'Tanggal\n${DateFormat('dd MMMM yyyy', 'id').format(DateTime.now())}',
        styles: const PosStyles(align: PosAlign.left));
    bytes += generator.text(
        'Jam\n${DateFormat('HH:mm').format(DateTime.now())}',
        styles: const PosStyles(align: PosAlign.left));
    bytes += generator.emptyLines(1);
    bytes += generator.text('Printer berhasil digunakan.',
        styles: const PosStyles(align: PosAlign.center));
    bytes += generator.emptyLines(1);
    bytes += generator.feed(3);
    bytes += generator.cut();

    return bytes;
  }

  static Future<List<int>> buildInvoiceReceipt(
    CashierTransaction tx,
    CashierInvoiceSettings settings,
  ) async {
    final profile = await _profile();
    final generator = Generator(PaperSize.mm80, profile);
    var bytes = <int>[];

    final format = DateFormat('dd/MM/yyyy HH:mm');

    if (settings.showLogo) {
      final logo = img.decodePng(await CashierInvoiceLogo.pngBytes());
      if (logo != null) {
        bytes += generator.image(logo, align: PosAlign.center);
      }
      bytes += generator.emptyLines(1);
    }
    bytes += generator.text(settings.shopName,
        styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += generator.text(settings.shopAddress,
        styles: const PosStyles(align: PosAlign.center));
    if (settings.wifiPassword.trim().isNotEmpty) {
      bytes += generator.text('WiFi: ${settings.wifiPassword.trim()}',
          styles: const PosStyles(align: PosAlign.center));
    }
    if (settings.instagram.trim().isNotEmpty) {
      bytes += generator.text(settings.instagram.trim(),
          styles: const PosStyles(align: PosAlign.center));
    }
    bytes += generator.hr();
    bytes += generator.emptyLines(1);
    bytes += generator.text('ORDER ID',
        styles: const PosStyles(align: PosAlign.center));
    bytes += generator.text(tx.displayId,
        styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += generator.emptyLines(1);
    bytes += generator.text('Tanggal: ${format.format(tx.createdAt)}');
    if (settings.showCashierName && tx.cashierName != null) {
      bytes += generator.text('Kasir: ${tx.cashierName}');
    }
    if (settings.showCustomerName && tx.customerName != null) {
      bytes += generator.text('Customer: ${tx.customerName}');
    }
    if (settings.showTableNumber &&
        tx.tableNumber != null &&
        tx.orderType != 'takeaway') {
      bytes += generator.text('Meja: ${tx.tableNumber}');
    }
    if (tx.orderType == 'takeaway') {
      bytes += generator.text('TAKEAWAY',
          styles: const PosStyles(bold: true));
    }
    bytes += generator.hr();

    bytes += generator.row([
      PosColumn(
          text: 'Item', width: 10, styles: const PosStyles(bold: true)),
      PosColumn(
          text: 'Qty', width: 2, styles: const PosStyles(bold: true)),
      PosColumn(
          text: 'Subtotal', width: 4, styles: const PosStyles(bold: true)),
    ]);
    bytes += generator.hr(ch: '-');

    for (final item in tx.items) {
      bytes += generator.row([
        PosColumn(text: item.nama, width: 10),
        PosColumn(text: '${item.quantity}', width: 2),
        PosColumn(
            text: Formatters.currency(item.subtotal),
            width: 4,
            styles: const PosStyles(align: PosAlign.right)),
      ]);
    }

    bytes += generator.hr();
    bytes += _totalRow(generator, 'Subtotal', Formatters.currency(tx.subtotal));
    bytes += generator.text('${tx.itemCount} Produk');
    if (tx.discount != null && tx.discount! > 0) {
      bytes += _totalRow(
          generator, 'Diskon', '-${Formatters.currency(tx.discount!)}');
    }
    bytes += generator.row([
      PosColumn(
          text: 'Total', width: 12, styles: const PosStyles(bold: true)),
      PosColumn(
          text: Formatters.currency(tx.grandTotal),
          width: 4,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
    ]);

    bytes += generator.hr();
    if (settings.showPaymentMethod) {
      bytes += generator.text('Pembayaran: ${tx.paymentMethod}');
      if (tx.amountReceived != null) {
        bytes += generator.text('Tunai: ${Formatters.currency(tx.amountReceived!)}');
        bytes += generator.text('Kembalian: ${Formatters.currency(tx.changeAmount ?? 0)}');
      }
      bytes += generator.emptyLines(1);
    }

    if (tx.status == 'refunded') {
      bytes += generator.text('STATUS: DIREFUND',
          styles: const PosStyles(bold: true));
      bytes += generator.text('Total Refund: ${Formatters.currency(tx.totalRefunded)}');
      bytes += generator.text('Alasan: ${tx.refundReason ?? '-'}');
      if (tx.refundedAt != null) {
        bytes += generator.text('Tgl Refund: ${format.format(tx.refundedAt!)}');
      }
    } else if (tx.status == 'partially_refunded') {
      bytes += generator.text('STATUS: DIREFUND SEBAGIAN',
          styles: const PosStyles(bold: true));
      bytes += generator.text('Total Refund: ${Formatters.currency(tx.totalRefunded)}');
      bytes += generator.text('Sisa Tagihan: ${Formatters.currency(tx.remainingAmount)}');
    } else {
      bytes += generator.text('STATUS: LUNAS',
          styles: const PosStyles(bold: true));
    }

    bytes += generator.emptyLines(1);
    bytes += generator.text(settings.printableFooter,
        styles: const PosStyles(align: PosAlign.center));
    if (settings.showQrCode) {
      bytes += generator.emptyLines(1);
      bytes += generator.qrcode(
        settings.qrPayload(tx),
        size: QRSize.size5,
        cor: QRCorrection.M,
      );
    }
    bytes += generator.feed(3);
    bytes += generator.cut();

    return bytes;
  }

  static List<int> _totalRow(
      Generator generator, String label, String value) {
    return generator.row([
      PosColumn(text: label, width: 12),
      PosColumn(
          text: value, width: 4, styles: const PosStyles(align: PosAlign.right)),
    ]);
  }
}
