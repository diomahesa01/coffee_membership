import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../utils/formatters.dart';
import '../models/shift_model.dart';
import '../providers/cashier_provider.dart';

class CloseShiftScreen extends ConsumerStatefulWidget {
  const CloseShiftScreen({super.key});

  @override
  ConsumerState<CloseShiftScreen> createState() => _CloseShiftScreenState();
}

class _CloseShiftScreenState extends ConsumerState<CloseShiftScreen> {
  final _actualCashController = TextEditingController();
  bool _isLoading = true;
  bool _isProcessing = false;
  CashierShift? _shift;
  int _actualCash = 0;
  String? _errorMessage;
  int _transactionsCount = 0;
  int _cashSales = 0;
  int _nonCashSales = 0;
  int _totalSales = 0;
  int _totalRefund = 0;
  int _totalDiscount = 0;

  @override
  void initState() {
    super.initState();
    _loadShiftData();
  }

  @override
  void dispose() {
    _actualCashController.dispose();
    super.dispose();
  }

  Future<void> _loadShiftData() async {
    final shift = ref.read(activeShiftProvider);
    if (shift == null) {
      setState(() => _isLoading = false);
      return;
    }
    setState(() {
      _shift = shift;
      _isLoading = false;
    });
    _loadTransactions(shift.id);
  }

  Future<void> _loadTransactions(String shiftId) async {
    try {
      final service = ref.read(cashierShiftServiceProvider);
      final transactions = await service.getShiftTransactions(shiftId);
      int cashSales = 0;
      int nonCashSales = 0;
      int totalSales = 0;
      int totalRefund = 0;
      int totalDiscount = 0;
      int count = 0;

      for (final tx in transactions) {
        if (tx.status != 'completed') continue;
        count++;
        totalSales += tx.grandTotal;
        totalDiscount += tx.discount ?? 0;
        if (tx.paymentMethod == 'Cash') {
          cashSales += tx.grandTotal;
        } else {
          nonCashSales += tx.grandTotal;
        }
      }

      final refundedTx = transactions.where((tx) => (tx.refundAmount ?? 0) > 0);
      for (final tx in refundedTx) {
        totalRefund += tx.refundAmount ?? 0;
      }

      if (mounted) {
        setState(() {
          _transactionsCount = count;
          _cashSales = cashSales;
          _nonCashSales = nonCashSales;
          _totalSales = totalSales;
          _totalRefund = totalRefund;
          _totalDiscount = totalDiscount;
        });
      }
    } catch (e) {
      debugPrint('[CLOSE SHIFT] Error loading transactions: $e');
    }
  }

  int get _expectedTotal {
    if (_shift == null) return 0;
    return _shift!.openingBalance + _cashSales;
  }

  int get _difference => _actualCash - _expectedTotal;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Tutup Shift',
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700, fontSize: 18)),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF3E2723)))
          : _shift == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outline,
                          size: 56, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text('Tidak ada shift yang aktif',
                          style: GoogleFonts.dmSans(
                              color: Colors.grey[600],
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    children: [
                      _buildInfoCard(),
                      const SizedBox(height: 16),
                      _buildSalesSummaryCard(),
                      if (_totalRefund > 0) ...[
                        const SizedBox(height: 16),
                        _buildRefundCard(),
                      ],
                      const SizedBox(height: 16),
                      _buildActualCashCard(),
                      const SizedBox(height: 24),
                      _buildCloseButton(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoCard() {
    final shift = _shift!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'SHIFT AKTIF',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.green[700],
                    letterSpacing: 1,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '#${shift.id.substring(0, 8).toUpperCase()}',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _summaryRow('Kasir', shift.cashierName),
          _summaryRow('Tanggal', DateFormat('EEEE, dd MMMM yyyy', 'id').format(shift.date)),
          _summaryRow('Jam Mulai', DateFormat('HH:mm', 'id').format(shift.startTime)),
          _summaryRow('Durasi', shift.durationText),
          const Divider(height: 24),
          _summaryRow(
            'Modal Awal',
            Formatters.currency(shift.openingBalance),
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSalesSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ringkasan Penjualan',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3E2723))),
          const SizedBox(height: 14),
          _summaryRow('Jumlah Transaksi', '$_transactionsCount'),
          _summaryRow('Penjualan Tunai', Formatters.currency(_cashSales)),
          _summaryRow('Penjualan Non-Tunai', Formatters.currency(_nonCashSales)),
          if (_totalDiscount > 0)
            _summaryRow('Total Diskon', '-${Formatters.currency(_totalDiscount)}'),
          if (_totalRefund > 0)
            _summaryRow('Total Refund', '-${Formatters.currency(_totalRefund)}'),
          const Divider(height: 24),
          _summaryRow(
            'Total Penjualan',
            Formatters.currency(_totalSales),
            isBold: true,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF3E2723).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Uang di Laci (Seharusnya)',
                    style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF3E2723))),
                Text(Formatters.currency(_expectedTotal),
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFD4A04A))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefundCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Refund',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3E2723))),
          const SizedBox(height: 14),
          _summaryRow('Total Refund', '-${Formatters.currency(_totalRefund)}'),
        ],
      ),
    );
  }

  Widget _buildActualCashCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hitung Uang di Laci',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3E2723))),
          const SizedBox(height: 6),
          Text(
            'Masukkan jumlah uang fisik yang ada di laci kasir.',
            style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[500]),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _actualCashController,
            keyboardType: TextInputType.number,
            style: GoogleFonts.dmSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF3E2723)),
            decoration: InputDecoration(
              prefixText: 'Rp ',
              prefixStyle: GoogleFonts.dmSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3E2723)),
              hintText: '0',
              hintStyle: GoogleFonts.dmSans(
                  fontSize: 20,
                  color: Colors.grey[300],
                  fontWeight: FontWeight.w700),
              filled: true,
              fillColor: const Color(0xFF3E2723).withValues(alpha: 0.04),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF3E2723)),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onChanged: (v) {
              setState(() {
                _actualCash = int.tryParse(v.replaceAll('.', '')) ?? 0;
                _errorMessage = null;
              });
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _quickNominal(_expectedTotal, 'Seharusnya'),
              for (final nominal in [100000, 50000, 20000, 10000])
                _quickNominal(nominal, Formatters.currency(nominal)),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Seharusnya',
                        style: GoogleFonts.dmSans(
                            fontSize: 13, color: Colors.grey[600])),
                    Text(Formatters.currency(_expectedTotal),
                        style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF3E2723))),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Uang Aktual',
                        style: GoogleFonts.dmSans(
                            fontSize: 13, color: Colors.grey[600])),
                    Text(Formatters.currency(_actualCash),
                        style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF3E2723))),
                  ],
                ),
                if (_actualCash > 0) ...[
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Selisih Kas',
                          style: GoogleFonts.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[600])),
                      Text(
                        _difference == 0
                            ? 'Rp 0'
                            : '${_difference > 0 ? '+' : '-'}Rp ${NumberFormat('#,###', 'id_ID').format(_difference.abs())}',
                        style: GoogleFonts.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _difference == 0
                              ? Colors.green[700]
                              : (_difference > 0
                                  ? Colors.green[700]
                                  : Colors.red[700]),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red[700], size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_errorMessage!,
                        style: GoogleFonts.dmSans(
                            color: Colors.red[700], fontSize: 13)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _quickNominal(int nominal, String label) {
    final isSelected = _actualCash == nominal && nominal > 0;
    return GestureDetector(
      onTap: () {
        setState(() {
          _actualCash = nominal;
          _actualCashController.text =
              nominal == 0 ? '' : NumberFormat('#,###', 'id_ID').format(nominal);
          _errorMessage = null;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF3E2723)
              : const Color(0xFF3E2723).withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isSelected ? const Color(0xFF3E2723) : Colors.grey[200]!),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF3E2723),
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.dmSans(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: isBold ? FontWeight.w600 : FontWeight.w400)),
          Text(value,
              style: GoogleFonts.dmSans(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
                color: const Color(0xFF3E2723),
              )),
        ],
      ),
    );
  }

  Widget _buildCloseButton() {
    final enabled = _actualCash > 0 && !_isProcessing;

    return GestureDetector(
      onTap: enabled ? _confirmCloseShift : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: enabled
              ? const LinearGradient(
                  colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                )
              : null,
          color: enabled ? null : Colors.grey[300],
          borderRadius: BorderRadius.circular(50),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: const Color(0xFF3E2723).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: _isProcessing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_rounded,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text('Tutup Shift',
                        style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w700,
                            color: enabled ? Colors.white : Colors.grey[500],
                            fontSize: 16)),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _confirmCloseShift() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Konfirmasi Tutup Shift',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pastikan data shift sudah benar:',
                style: GoogleFonts.dmSans(fontSize: 13)),
            const SizedBox(height: 12),
            _confirmRow('Modal Awal', Formatters.currency(_shift!.openingBalance)),
            _confirmRow('Total Penjualan', Formatters.currency(_totalSales)),
            _confirmRow('Total Seharusnya', Formatters.currency(_expectedTotal)),
            _confirmRow('Uang Aktual', Formatters.currency(_actualCash)),
            const Divider(height: 20),
            _confirmRow(
              'Selisih Kas',
              _difference == 0
                  ? 'Rp 0'
                  : '${_difference > 0 ? '+' : '-'}Rp ${NumberFormat('#,###', 'id_ID').format(_difference.abs())}',
              isBold: true,
            ),
            const SizedBox(height: 16),
            Text(
              'Shift tidak dapat dibuka kembali setelah ditutup.',
              style: GoogleFonts.dmSans(
                fontSize: 12,
                color: Colors.red[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal',
                style: GoogleFonts.dmSans(color: Colors.grey)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF3E2723),
            ),
            child: Text('Tutup Shift',
                style: GoogleFonts.dmSans(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _closeShift();
    }
  }

  Widget _confirmRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.dmSans(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: isBold ? FontWeight.w700 : FontWeight.w400)),
          Text(value,
              style: GoogleFonts.dmSans(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
                color: const Color(0xFF3E2723),
              )),
        ],
      ),
    );
  }

  Future<void> _closeShift() async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final shift = _shift!;
      final service = ref.read(cashierShiftServiceProvider);

      await service.closeShift(
        shiftId: shift.id,
        closingBalance: _actualCash,
      );

      ref.read(activeShiftProvider.notifier).clear();

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on FirebaseException catch (e) {
      setState(() {
        _errorMessage = 'Database error: ${e.message}';
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isProcessing = false;
      });
    }
  }
}
