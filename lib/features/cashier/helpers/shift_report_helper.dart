import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/shift_model.dart';
import '../models/transaction_model.dart';

class CashierShiftReportHelper {
  static Future<void> printShiftReport(
    CashierShift shift,
    List<CashierTransaction> transactions,
  ) async {
    final pdf = await _buildPdf(shift, transactions);
    await Printing.layoutPdf(
      onLayout: (_) => pdf,
      name: 'Shift_Report_${shift.id.substring(0, 8).toUpperCase()}',
    );
  }

  static Future<Uint8List> _buildPdf(
    CashierShift shift,
    List<CashierTransaction> transactions,
  ) async {
    final doc = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final currency = NumberFormat('#,###', 'id_ID');

    final completedTx =
        transactions.where((t) => t.status == 'completed').toList();
    final refundedTx = transactions.where((t) => (t.refundAmount ?? 0) > 0);
    final totalRefund = refundedTx.fold<int>(0, (sum, t) => sum + (t.refundAmount ?? 0));
    final totalDiscount = completedTx.fold<int>(0, (sum, t) => sum + (t.discount ?? 0));
    final cashTx = completedTx.where((t) => t.paymentMethod == 'Cash');
    final nonCashTx = completedTx.where((t) => t.paymentMethod != 'Cash');
    final totalCash = cashTx.fold<int>(0, (sum, t) => sum + t.grandTotal);
    final totalNonCash = nonCashTx.fold<int>(0, (sum, t) => sum + t.grandTotal);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(16),
        build: (ctx) => [
          pw.Center(
            child: pw.Text('COFFEE SHOP',
                style: pw.Theme.of(ctx).header0),
          ),
          pw.Text(
            'LAPORAN SHIFT',
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 12,
            ),
          ),
          pw.Divider(),
          pw.SizedBox(height: 8),
          _row('Kasir', shift.cashierName),
          _row('Tanggal', dateFormat.format(shift.date)),
          _row('Jam Masuk', dateFormat.format(shift.startTime)),
          if (shift.endTime != null)
            _row('Jam Keluar', dateFormat.format(shift.endTime!)),
          _row('Durasi', shift.durationText),
          pw.Divider(),
          _row('Modal Awal', 'Rp ${currency.format(shift.openingBalance)}'),
          _row('Jumlah Transaksi', '${completedTx.length}'),
          _row('Total Penjualan', 'Rp ${currency.format(shift.totalSales)}'),
          if (totalRefund > 0)
            _row('Total Refund', '-Rp ${currency.format(totalRefund)}'),
          if (totalDiscount > 0)
            _row('Total Diskon', '-Rp ${currency.format(totalDiscount)}'),
          pw.Divider(),
          _row('Tunai', 'Rp ${currency.format(totalCash)}'),
          _row('Non Tunai', 'Rp ${currency.format(totalNonCash)}'),
          pw.Divider(),
          _row('Total Seharusnya', 'Rp ${currency.format(shift.expectedTotal)}'),
          if (shift.closingBalance != null)
            _row('Uang Aktual', 'Rp ${currency.format(shift.closingBalance!)}'),
          if (shift.difference != null)
            _row(
              'Selisih Kas',
              shift.difference == 0
                  ? 'Rp 0'
                  : '${shift.difference! > 0 ? '+' : '-'}Rp ${currency.format(shift.difference!.abs())}',
            ),
          pw.SizedBox(height: 8),
          pw.Divider(),
          pw.Text('STATUS: ${shift.isOpen ? 'OPEN' : 'CLOSED'}',
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: shift.isOpen ? PdfColors.green700 : PdfColors.grey700,
              )),
          pw.SizedBox(height: 16),
          pw.Text(
            'Dicetak pada ${dateFormat.format(DateTime.now())}',
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 10)),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
