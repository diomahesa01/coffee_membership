import 'dart:io';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import '../../../utils/formatters.dart';
import '../models/recap_data.dart';
import '../models/transaction_model.dart';

class RecapReportHelper {
  static String _statusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'Lunas';
      case 'partially_refunded':
        return 'Refund Sebagian';
      case 'refunded':
        return 'Direfund';
      default:
        return status;
    }
  }
  static String _stamp(DateTime start, DateTime end) {
    final fmt = DateFormat('yyyyMMdd');
    return '${fmt.format(start)}-${fmt.format(end.subtract(const Duration(days: 1)))}';
  }

  static Future<void> printRecap({
    required RecapData recap,
    required DateTime startDate,
    required DateTime endDate,
    required String periodLabel,
    required String cashierName,
    List<CashierTransaction> transactions = const [],
  }) async {
    final bytes = await buildPdf(
      recap: recap,
      startDate: startDate,
      endDate: endDate,
      periodLabel: periodLabel,
      cashierName: cashierName,
      transactions: transactions,
    );
    await Printing.layoutPdf(
      onLayout: (_) => bytes,
      name: 'Rekap_Penjualan_${_stamp(startDate, endDate)}',
    );
  }

  static Future<Uint8List> buildPdf({
    required RecapData recap,
    required DateTime startDate,
    required DateTime endDate,
    required String periodLabel,
    required String cashierName,
    List<CashierTransaction> transactions = const [],
  }) async {
    final doc = pw.Document();
    final peakHour = recap.peakHour;
    final peakDay = recap.peakDay;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (ctx) => [
          pw.Center(
            child: pw.Text('COFFEE SHOP', style: pw.Theme.of(ctx).header0),
          ),
          pw.SizedBox(height: 2),
          pw.Center(
            child: pw.Text(
              'LAPORAN REKAPITULASI PENJUALAN',
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Center(
            child: pw.Text('Periode: $periodLabel', style: const pw.TextStyle(fontSize: 10)),
          ),
          pw.Center(
            child: pw.Text('Kasir: $cashierName', style: const pw.TextStyle(fontSize: 10)),
          ),
          pw.Center(
            child: pw.Text(
              'Dicetak: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
              style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Divider(),
          pw.SizedBox(height: 10),
          _pdfSectionTitle('RINGKASAN'),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Keterangan', 'Nilai'],
            data: [
              ['Total Transaksi', '${recap.totalTransactions}'],
              ['Total Omzet', Formatters.currency(recap.totalRevenue)],
              ['Total Produk Terjual', '${recap.totalItems}'],
              ['Rata-rata per Transaksi', Formatters.currency(recap.avgTransactionValue)],
              ['Total Diskon', '-${Formatters.currency(recap.totalDiscount)}'],
              ['Total Refund', '-${Formatters.currency(recap.totalRefund)}'],
              ['Transaksi Refund', '${recap.refundCount} (${recap.fullRefundCount} refund penuh)'],
              [
                'Jam Teramai',
                peakHour != null
                    ? '${peakHour.toString().padLeft(2, '0')}.00 - ${(peakHour + 1).toString().padLeft(2, '0')}.00'
                    : '-',
              ],
              [
                'Hari Teramai',
                peakDay != null
                    ? DateFormat('EEEE, dd MMM yyyy', 'id').format(peakDay.date)
                    : '-',
              ],
            ],
            headerDecoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFF3E2723)),
            headerStyle: pw.TextStyle(
              fontSize: 9,
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
            ),
            headerAlignment: pw.Alignment.centerLeft,
            cellStyle: const pw.TextStyle(fontSize: 9),
            columnWidths: {
              0: const pw.FractionColumnWidth(0.55),
              1: const pw.FractionColumnWidth(0.45),
            },
          ),
          pw.SizedBox(height: 14),
          _pdfSectionTitle('METODE PEMBAYARAN'),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Metode', 'Transaksi', 'Omzet'],
            data: [
              for (final p in recap.payments)
                [p.method, '${p.count}', Formatters.currency(p.revenue)],
            ],
            headerDecoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFF3E2723)),
            headerStyle: pw.TextStyle(
              fontSize: 9,
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
            ),
            headerAlignment: pw.Alignment.centerLeft,
            cellStyle: const pw.TextStyle(fontSize: 9),
          ),
          pw.SizedBox(height: 14),
          _pdfSectionTitle('MENU TERLARIS'),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['#', 'Menu', 'Kategori', 'Qty', 'Omzet'],
            data: [
              for (var i = 0; i < recap.menuSales.length && i < 100; i++)
                [
                  '${i + 1}',
                  recap.menuSales[i].nama,
                  recap.menuSales[i].kategori ?? '-',
                  '${recap.menuSales[i].quantity}',
                  Formatters.currency(recap.menuSales[i].revenue),
                ],
            ],
            headerDecoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFF3E2723)),
            headerStyle: pw.TextStyle(
              fontSize: 9,
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
            ),
            headerAlignment: pw.Alignment.centerLeft,
            cellStyle: const pw.TextStyle(fontSize: 9),
            columnWidths: {
              0: const pw.FractionColumnWidth(0.05),
              1: const pw.FractionColumnWidth(0.4),
              2: const pw.FractionColumnWidth(0.2),
              3: const pw.FractionColumnWidth(0.1),
              4: const pw.FractionColumnWidth(0.25),
            },
          ),
          pw.SizedBox(height: 14),
          _pdfSectionTitle('PENJUALAN PER KATEGORI'),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Kategori', 'Qty', 'Omzet'],
            data: [
              for (final c in recap.categories)
                [c.nama, '${c.quantity}', Formatters.currency(c.revenue)],
            ],
            headerDecoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFF3E2723)),
            headerStyle: pw.TextStyle(
              fontSize: 9,
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
            ),
            headerAlignment: pw.Alignment.centerLeft,
            cellStyle: const pw.TextStyle(fontSize: 9),
          ),
          pw.SizedBox(height: 14),
          _pdfSectionTitle('DAFTAR TRANSAKSI'),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Order ID', 'Tanggal', 'Metode', 'Status', 'Total'],
            data: [
              for (final t in [...transactions]
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
                [
                  t.displayId,
                  DateFormat('dd/MM/yyyy HH:mm').format(t.createdAt),
                  t.paymentMethod,
                  _statusLabel(t.status),
                  Formatters.currency(t.grandTotal),
                ],
            ],
            headerDecoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFF3E2723)),
            headerStyle: pw.TextStyle(
              fontSize: 9,
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
            ),
            headerAlignment: pw.Alignment.centerLeft,
            cellStyle: const pw.TextStyle(fontSize: 8),
            columnWidths: {
              0: const pw.FractionColumnWidth(0.26),
              1: const pw.FractionColumnWidth(0.22),
              2: const pw.FractionColumnWidth(0.16),
              3: const pw.FractionColumnWidth(0.16),
              4: const pw.FractionColumnWidth(0.2),
            },
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _pdfSectionTitle(String title) {
    return pw.Text(
      title,
      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
    );
  }

  static Future<File> buildExcelFile({
    required RecapData recap,
    required DateTime startDate,
    required DateTime endDate,
    required String periodLabel,
    List<CashierTransaction> transactions = const [],
  }) async {
    final workbook = xlsio.Workbook();
    final peakHour = recap.peakHour;
    final peakDay = recap.peakDay;

    final summarySheet = workbook.worksheets[0];
    summarySheet.name = 'Ringkasan';

    final title = summarySheet.getRangeByName('A1');
    title.setText('LAPORAN REKAPITULASI PENJUALAN');
    title.cellStyle.bold = true;
    title.cellStyle.fontSize = 14;
    title.cellStyle.fontColor = '#3E2723';

    summarySheet.getRangeByName('A2').setText('COFFEE SHOP');
    summarySheet.getRangeByName('A3').setText('Periode: $periodLabel');
    summarySheet
        .getRangeByName('A4')
        .setText('Dicetak: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}');

    var row = 6;
    _writeRow(summarySheet, row, const ['RINGKASAN'], header: true);
    row++;
    final summaryRows = [
      ['Total Transaksi', '${recap.totalTransactions}'],
      ['Total Omzet', Formatters.currency(recap.totalRevenue)],
      ['Total Produk Terjual', '${recap.totalItems}'],
      ['Rata-rata per Transaksi', Formatters.currency(recap.avgTransactionValue)],
      ['Total Diskon', '-${Formatters.currency(recap.totalDiscount)}'],
      ['Total Refund', '-${Formatters.currency(recap.totalRefund)}'],
      ['Transaksi Refund', '${recap.refundCount} (${recap.fullRefundCount} refund penuh)'],
      [
        'Jam Teramai',
        peakHour != null
            ? '${peakHour.toString().padLeft(2, '0')}.00 - ${(peakHour + 1).toString().padLeft(2, '0')}.00'
            : '-',
      ],
      [
        'Hari Teramai',
        peakDay != null
            ? DateFormat('EEEE, dd MMM yyyy', 'id').format(peakDay.date)
            : '-',
      ],
    ];
    for (final r in summaryRows) {
      _writeRow(summarySheet, row, r);
      row++;
    }

    row += 2;
    _writeRow(summarySheet, row, const ['METODE PEMBAYARAN'], header: true);
    row++;
    _writeRow(summarySheet, row, const ['Metode', 'Transaksi', 'Omzet'], header: true);
    row++;
    for (final p in recap.payments) {
      _writeRow(summarySheet, row, [p.method, '${p.count}', Formatters.currency(p.revenue)]);
      row++;
    }

    summarySheet.autoFitColumn(1);
    summarySheet.autoFitColumn(2);

    final menuSheet = workbook.worksheets.add();
    menuSheet.name = 'Menu';
    _writeRow(menuSheet, 1, const ['#', 'Nama Menu', 'Kategori', 'Qty Terjual', 'Omzet'], header: true);
    for (var i = 0; i < recap.menuSales.length; i++) {
      final m = recap.menuSales[i];
      _writeRow(menuSheet, i + 2, [
        '${i + 1}',
        m.nama,
        m.kategori ?? '-',
        '${m.quantity}',
        Formatters.currency(m.revenue),
      ]);
    }
    menuSheet.autoFitColumn(1);
    menuSheet.autoFitColumn(2);
    menuSheet.autoFitColumn(3);
    menuSheet.autoFitColumn(4);
    menuSheet.autoFitColumn(5);

    final categorySheet = workbook.worksheets.add();
    categorySheet.name = 'Kategori';
    _writeRow(categorySheet, 1, const ['Kategori', 'Qty Terjual', 'Omzet'], header: true);
    for (var i = 0; i < recap.categories.length; i++) {
      final c = recap.categories[i];
      _writeRow(categorySheet, i + 2, [c.nama, '${c.quantity}', Formatters.currency(c.revenue)]);
    }
    categorySheet.autoFitColumn(1);
    categorySheet.autoFitColumn(2);
    categorySheet.autoFitColumn(3);

    final txSheet = workbook.worksheets.add();
    txSheet.name = 'Transaksi';
    _writeRow(txSheet, 1,
        const ['Order ID', 'Tanggal', 'Metode', 'Status', 'Total'], header: true);
    final sortedTx = [...transactions]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');
    for (var i = 0; i < sortedTx.length; i++) {
      final t = sortedTx[i];
      _writeRow(txSheet, i + 2, [
        t.displayId,
        dateFmt.format(t.createdAt),
        t.paymentMethod,
        _statusLabel(t.status),
        Formatters.currency(t.grandTotal),
      ]);
    }
    txSheet.autoFitColumn(1);
    txSheet.autoFitColumn(2);
    txSheet.autoFitColumn(3);
    txSheet.autoFitColumn(4);
    txSheet.autoFitColumn(5);

    final bytes = workbook.saveAsStream();
    workbook.dispose();

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/Rekap_Penjualan_${_stamp(startDate, endDate)}.xlsx');
    await file.writeAsBytes(bytes);
    return file;
  }

  static Future<void> shareExcel({
    required RecapData recap,
    required DateTime startDate,
    required DateTime endDate,
    required String periodLabel,
    List<CashierTransaction> transactions = const [],
  }) async {
    final file = await buildExcelFile(
      recap: recap,
      startDate: startDate,
      endDate: endDate,
      periodLabel: periodLabel,
      transactions: transactions,
    );
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: 'Rekapitulasi Penjualan'),
    );
  }

  static String _colName(int index) {
    const letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'];
    return letters[index - 1];
  }

  static void _writeRow(
    xlsio.Worksheet sheet,
    int row,
    List<String> cells, {
    bool header = false,
  }) {
    for (var c = 0; c < cells.length; c++) {
      final range = sheet.getRangeByName('${_colName(c + 1)}$row');
      range.setText(cells[c]);
      if (header) {
        range.cellStyle.bold = true;
        range.cellStyle.fontColor = '#FFFFFF';
        range.cellStyle.backColor = '#3E2723';
      }
    }
  }
}
