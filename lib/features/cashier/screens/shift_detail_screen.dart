import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../helpers/shift_report_helper.dart';
import '../models/shift_model.dart';
import '../models/transaction_model.dart';
import '../providers/cashier_provider.dart';

class ShiftDetailScreen extends ConsumerStatefulWidget {
  final CashierShift shift;

  const ShiftDetailScreen({super.key, required this.shift});

  @override
  ConsumerState<ShiftDetailScreen> createState() => _ShiftDetailScreenState();
}

class _ShiftDetailScreenState extends ConsumerState<ShiftDetailScreen> {
  List<CashierTransaction> _transactions = [];
  bool _isLoadingTx = true;
  bool _isPrinting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      final service = ref.read(cashierShiftServiceProvider);
      final txs = await service.getShiftTransactions(widget.shift.id);
      if (mounted) {
        setState(() {
          _transactions = txs;
          _isLoadingTx = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoadingTx = false;
        });
      }
    }
  }

  Future<void> _printReport() async {
    if (_isPrinting) return;
    setState(() => _isPrinting = true);
    try {
      await CashierShiftReportHelper.printShiftReport(
        widget.shift,
        _transactions,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mencetak: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shift = widget.shift;
    final currencyFmt = NumberFormat('#,###', 'id_ID');

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Detail Shift',
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700, fontSize: 18)),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatusBanner(shift),
          const SizedBox(height: 16),
          _buildInfoCard(shift),
          const SizedBox(height: 16),
          _buildSalesCard(shift, currencyFmt),
          const SizedBox(height: 16),
          _buildCashCard(shift, currencyFmt),
          const SizedBox(height: 16),
          _buildTransactionsCard(currencyFmt),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: _isPrinting ? null : _printReport,
              icon: _isPrinting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.print),
              label: const Text('Print Laporan Shift'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF3E2723),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildStatusBanner(CashierShift shift) {
    final isOpen = shift.isOpen;
    final bgColor = isOpen ? Colors.green[50]! : Colors.grey[100]!;
    final fgColor = isOpen ? Colors.green[700]! : Colors.grey[600]!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(isOpen ? Icons.lock_open_rounded : Icons.lock_rounded,
              color: fgColor, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOpen ? 'SHIFT AKTIF' : 'SHIFT SELESAI',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: fgColor,
                  ),
                ),
                Text(
                  '#${shift.id.substring(0, 8).toUpperCase()}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: fgColor.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(CashierShift shift) {
    return _card(
      title: 'Informasi Shift',
      children: [
        _infoRow('Kasir', shift.cashierName),
        _infoRow('Tanggal', DateFormat('EEEE, dd MMMM yyyy', 'id').format(shift.date)),
        _infoRow('Jam Masuk', DateFormat('HH:mm', 'id').format(shift.startTime)),
        _infoRow(
          'Jam Keluar',
          shift.endTime != null
              ? DateFormat('HH:mm', 'id').format(shift.endTime!)
              : '-',
        ),
        _infoRow('Durasi', shift.durationText),
      ],
    );
  }

  Widget _buildSalesCard(CashierShift shift, NumberFormat currencyFmt) {
    return _card(
      title: 'Ringkasan Penjualan',
      children: [
        _infoRow('Modal Awal', 'Rp ${currencyFmt.format(shift.openingBalance)}'),
        _infoRow('Jumlah Transaksi', '${shift.totalTransactions}'),
        _infoRow('Total Penjualan', 'Rp ${currencyFmt.format(shift.totalSales)}'),
        if (shift.totalDiscount > 0)
          _infoRow('Total Diskon', '-Rp ${currencyFmt.format(shift.totalDiscount)}'),
        if (shift.totalRefund > 0)
          _infoRow('Total Refund', '-Rp ${currencyFmt.format(shift.totalRefund)}'),
        _infoRow('Penjualan Tunai', 'Rp ${currencyFmt.format(shift.totalCashSales)}'),
        _infoRow(
            'Penjualan Non-Tunai', 'Rp ${currencyFmt.format(shift.totalNonCashSales)}'),
      ],
    );
  }

  Widget _buildCashCard(CashierShift shift, NumberFormat currencyFmt) {
    return _card(
      title: 'Kas',
      children: [
        _infoRow('Total Seharusnya', 'Rp ${currencyFmt.format(shift.expectedTotal)}'),
        if (shift.closingBalance != null)
          _infoRow(
              'Uang Aktual', 'Rp ${currencyFmt.format(shift.closingBalance!)}'),
        if (shift.difference != null) ...[
          const Divider(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Selisih Kas',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  shift.difference == 0
                      ? 'Rp 0'
                      : '${shift.difference! > 0 ? '+' : '-'}Rp '
                          '${currencyFmt.format(shift.difference!.abs())}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: shift.difference! < 0
                        ? Colors.red[700]
                        : Colors.green[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTransactionsCard(NumberFormat currencyFmt) {
    if (_isLoadingTx) {
      return _card(
        title: 'Transaksi Shift',
        children: const [
          Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFF3E2723)),
            ),
          ),
        ],
      );
    }

    if (_error != null) {
      return _card(
        title: 'Transaksi Shift',
        children: [
          Text(
            'Gagal memuat transaksi.',
            style: GoogleFonts.inter(color: Colors.red[700], fontSize: 13),
          ),
        ],
      );
    }

    return _card(
      title: 'Transaksi Shift',
      children: _transactions.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Belum ada transaksi.',
                  style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 13),
                ),
              ),
            ]
          : _transactions.take(10).map((tx) {
              final isRefunded =
                  tx.status == 'refunded' || tx.status == 'partially_refunded';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx.displayId,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${tx.paymentMethod} - '
                            '${DateFormat('HH:mm', 'id').format(tx.createdAt)}',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Rp ${currencyFmt.format(tx.grandTotal)}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isRefunded ? Colors.grey[400] : const Color(0xFF3E2723),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
    );
  }

  Widget _card({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF3E2723),
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: GoogleFonts.inter(
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
