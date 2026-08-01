import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../utils/formatters.dart';
import '../helpers/recap_report_helper.dart';
import '../models/recap_data.dart';
import '../models/shift_model.dart';
import '../models/transaction_model.dart';
import '../providers/cashier_provider.dart';
import 'shift_detail_screen.dart';

enum _RecapPeriod { hariIni, kemarin, mingguIni, bulanIni, custom }

class CashierRecapScreen extends ConsumerStatefulWidget {
  final VoidCallback? onBack;

  const CashierRecapScreen({super.key, this.onBack});

  @override
  ConsumerState<CashierRecapScreen> createState() => _CashierRecapScreenState();
}

class _CashierRecapScreenState extends ConsumerState<CashierRecapScreen> {
  static const _periodLabels = {
    _RecapPeriod.hariIni: 'Hari Ini',
    _RecapPeriod.kemarin: 'Kemarin',
    _RecapPeriod.mingguIni: 'Minggu Ini',
    _RecapPeriod.bulanIni: 'Bulan Ini',
    _RecapPeriod.custom: 'Custom',
  };

  _RecapPeriod _selectedPeriod = _RecapPeriod.hariIni;
  DateTimeRange? _customRange;
  int _retryKey = 0;
  List<CashierTransaction> _loaded = const [];
  bool _isExporting = false;

  (DateTime, DateTime) _getDateRange() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (_selectedPeriod) {
      case _RecapPeriod.hariIni:
        return (today, today.add(const Duration(days: 1)));
      case _RecapPeriod.kemarin:
        final yesterday = today.subtract(const Duration(days: 1));
        return (yesterday, today);
      case _RecapPeriod.mingguIni:
        final start =
            today.subtract(Duration(days: today.weekday - DateTime.monday));
        return (start, start.add(const Duration(days: 7)));
      case _RecapPeriod.bulanIni:
        final start = DateTime(today.year, today.month, 1);
        return (start, DateTime(today.year, today.month + 1, 1));
      case _RecapPeriod.custom:
        final range = _customRange ??
            DateTimeRange(start: today, end: today.add(const Duration(days: 1)));
        return (range.start, range.end);
    }
  }

  String _formatDateRange(DateTime start, DateTime end) {
    final last = end.subtract(const Duration(days: 1));
    switch (_selectedPeriod) {
      case _RecapPeriod.hariIni:
        return 'Hari Ini \u00B7 ${Formatters.date(start)}';
      case _RecapPeriod.kemarin:
        return 'Kemarin \u00B7 ${Formatters.date(start)}';
      case _RecapPeriod.mingguIni:
        return '${Formatters.date(start)} - ${Formatters.date(last)}';
      case _RecapPeriod.bulanIni:
        return DateFormat('MMMM yyyy', 'id').format(start);
      case _RecapPeriod.custom:
        return '${Formatters.date(start)} - ${Formatters.date(last)}';
    }
  }

  bool _isHourlyView(DateTime start, DateTime end) {
    return end.difference(start).inDays <= 2;
  }

  Future<void> _pickDateRange() async {
    final (start, end) = _getDateRange();
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: start,
        end: end.subtract(const Duration(days: 1)),
      ),
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF3E2723),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _customRange = DateTimeRange(
          start: picked.start,
          end: picked.end.add(const Duration(days: 1)),
        );
        _selectedPeriod = _RecapPeriod.custom;
      });
    }
  }

  bool _ensureData() {
    if (_loaded.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Belum ada data penjualan untuk diexport.',
            style: GoogleFonts.dmSans(),
          ),
          backgroundColor: const Color(0xFF3E2723),
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _printReport() async {
    if (!_ensureData()) return;
    final (startDate, endDate) = _getDateRange();
    final recap = RecapAggregator.aggregate(_loaded);
    final cashierName =
        FirebaseAuth.instance.currentUser?.displayName ?? 'Kasir';
    setState(() => _isExporting = true);
    try {
      await RecapReportHelper.printRecap(
        recap: recap,
        startDate: startDate,
        endDate: endDate,
        periodLabel: _formatDateRange(startDate, endDate),
        cashierName: cashierName,
        transactions: _loaded,
      );
    } catch (error, stack) {
      debugPrint('[RECAP PRINT] ===== PRINT FAILED =====');
      debugPrint('[RECAP PRINT] $error\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal mencetak laporan: $error',
              style: GoogleFonts.dmSans(),
            ),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportExcel() async {
    if (!_ensureData()) return;
    final (startDate, endDate) = _getDateRange();
    final recap = RecapAggregator.aggregate(_loaded);
    setState(() => _isExporting = true);
    try {
      await RecapReportHelper.shareExcel(
        recap: recap,
        startDate: startDate,
        endDate: endDate,
        periodLabel: _formatDateRange(startDate, endDate),
        transactions: _loaded,
      );
    } catch (error, stack) {
      debugPrint('[RECAP EXCEL] ===== EXCEL EXPORT FAILED =====');
      debugPrint('[RECAP EXCEL] $error\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal membuat file Excel: $error',
              style: GoogleFonts.dmSans(),
            ),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (startDate, endDate) = _getDateRange();
    final transactionService = ref.read(cashierTransactionProvider);
    final stream =
        transactionService.getTransactionsInPeriod(startDate, endDate);

    return Container(
      color: const Color(0xFFFDF6EE),
      child: Column(
        children: [
          _buildHeader(),
          if (_isExporting)
            const LinearProgressIndicator(
              minHeight: 2,
              color: Color(0xFFD4A04A),
              backgroundColor: Colors.transparent,
            ),
          _buildPeriodSelector(startDate, endDate),
          Expanded(
            child: StreamBuilder<List<CashierTransaction>>(
              key: ValueKey(
                  'recap_${_retryKey}_${_selectedPeriod}_${startDate.millisecondsSinceEpoch}_${endDate.millisecondsSinceEpoch}'),
              stream: stream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  final error = snapshot.error;
                  debugPrint('[RECAP ERROR] ===== RECAP LOAD FAILED =====');
                  debugPrint('[RECAP ERROR] Type: ${error.runtimeType}');
                  debugPrint('[RECAP ERROR] Message: $error');
                  if (error is FirebaseException) {
                    debugPrint('[RECAP ERROR] Firebase code: ${error.code}');
                    debugPrint(
                        '[RECAP ERROR] Firebase message: ${error.message}');
                  }
                  return _buildErrorState();
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child:
                        CircularProgressIndicator(color: Color(0xFF3E2723)),
                  );
                }

                _loaded = snapshot.data ?? const [];

                final recap = RecapAggregator.aggregate(_loaded);
                if (recap.totalTransactions == 0) {
                  return _buildEmptyState();
                }

                return _buildContent(recap, startDate, endDate);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: widget.onBack,
                child: const Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: 24),
              ),
              const Spacer(),
              _HeaderIconButton(
                icon: Icons.print_rounded,
                onTap: _isExporting ? null : _printReport,
              ),
              const SizedBox(width: 8),
              _HeaderIconButton(
                icon: Icons.grid_on_rounded,
                onTap: _isExporting ? null : _exportExcel,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Rekapitulasi Penjualan',
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Analisis penjualan berdasarkan periode',
            style: GoogleFonts.dmSans(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(DateTime startDate, DateTime endDate) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _RecapPeriod.values.map((period) {
                final selected = _selectedPeriod == period;
                return GestureDetector(
                  onTap: () => setState(() => _selectedPeriod = period),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color:
                          selected ? const Color(0xFF3E2723) : Colors.white,
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFF3E2723)
                            : Colors.grey[300]!,
                      ),
                    ),
                    child: Text(
                      _periodLabels[period]!,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color:
                            selected ? Colors.white : const Color(0xFF3E2723),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: _pickDateRange,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_month_rounded,
                      color: const Color(0xFF3E2723).withValues(alpha: 0.5),
                      size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _formatDateRange(startDate, endDate),
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF3E2723),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Icons.edit_calendar_rounded,
                      color: Colors.grey[500], size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(RecapData recap, DateTime startDate, DateTime endDate) {
    final bestSellers = recap.menuSales.take(5).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _buildSummaryCards(recap),
        const SizedBox(height: 20),
        _buildChartCard(recap, _isHourlyView(startDate, endDate)),
        const SizedBox(height: 20),
        if (bestSellers.isNotEmpty) ...[
          _buildSectionTitle('Menu Terlaris'),
          const SizedBox(height: 10),
          _buildBestSellers(bestSellers),
          const SizedBox(height: 20),
        ],
        if (recap.categories.isNotEmpty) ...[
          _buildSectionTitle('Penjualan per Kategori'),
          const SizedBox(height: 10),
          _buildCategoryCard(recap.categories),
          const SizedBox(height: 20),
        ],
        if (recap.payments.isNotEmpty) ...[
          _buildSectionTitle('Metode Pembayaran'),
          const SizedBox(height: 10),
          _buildPaymentCard(recap.payments),
          const SizedBox(height: 20),
        ],
        _buildSectionTitle('Diskon & Refund'),
        const SizedBox(height: 10),
        _buildDiscountRefundCard(recap),
        const SizedBox(height: 20),
        _ShiftsSection(startDate: startDate, endDate: endDate),
        const SizedBox(height: 20),
        _buildSectionTitle('Detail Penjualan'),
        const SizedBox(height: 10),
        ...recap.menuSales.map(_buildMenuSalesCard),
      ],
    );
  }

  Widget _buildSummaryCards(RecapData recap) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                icon: Icons.monetization_on_rounded,
                label: 'Total Omzet',
                value: Formatters.currency(recap.totalRevenue),
                color: const Color(0xFF3E2723),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                icon: Icons.receipt_long_rounded,
                label: 'Total Transaksi',
                value: '${recap.totalTransactions}',
                color: const Color(0xFF5D4037),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                icon: Icons.shopping_bag_rounded,
                label: 'Produk Terjual',
                value: '${recap.totalItems}',
                color: const Color(0xFFD4A04A),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                icon: Icons.trending_up_rounded,
                label: 'Rata-rata / Transaksi',
                value: Formatters.currency(recap.avgTransactionValue),
                color: const Color(0xFF8D6E63),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChartCard(RecapData recap, bool showHourly) {
    final List<int> values;
    final List<String> labels;
    final String peakText;
    final bool showValues;

    if (showHourly) {
      values = recap.hourlyRevenue;
      labels = List.generate(
          24, (h) => h % 3 == 0 ? h.toString().padLeft(2, '0') : '');
      final peak = recap.peakHour;
      peakText = peak != null
          ? 'Jam teramai ${peak.toString().padLeft(2, '0')}.00 - '
              '${(peak + 1).toString().padLeft(2, '0')}.00 \u00B7 '
              '${recap.hourlyTransactions[peak]} transaksi'
          : 'Belum ada transaksi per jam';
      showValues = false;
    } else {
      values = recap.dailySales.map((d) => d.revenue).toList();
      final n = values.length;
      final step = (n / 10).ceil();
      labels = List.generate(
        n,
        (i) => i % step == 0
            ? DateFormat('d MMM', 'id').format(recap.dailySales[i].date)
            : '',
      );
      final peak = recap.peakDay;
      peakText = peak != null
          ? 'Hari teramai '
              '${DateFormat('EEEE, d MMM yyyy', 'id').format(peak.date)} '
              '\u00B7 ${Formatters.currency(peak.revenue)}'
          : 'Belum ada transaksi per hari';
      showValues = n <= 10;
    }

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
            'Grafik Penjualan',
            style: GoogleFonts.playfairDisplay(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF3E2723),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            showHourly ? 'Omzet per jam' : 'Omzet per hari',
            style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[500]),
          ),
          const SizedBox(height: 16),
          _buildBarChart(values: values, labels: labels, showValues: showValues),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  size: 14, color: Color(0xFFD4A04A)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  peakText,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF3E2723),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart({
    required List<int> values,
    required List<String> labels,
    required bool showValues,
  }) {
    const barHeightMax = 130.0;
    final maxValue = values.fold<int>(0, (m, v) => math.max(m, v));

    return SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (index) {
          final value = values[index];
          final height =
              maxValue == 0 ? 0.0 : (value / maxValue) * barHeightMax;
          final isMax = maxValue > 0 && value == maxValue;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (showValues)
                  Text(
                    value == 0 ? '' : Formatters.points(value),
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                const SizedBox(height: 2),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: height,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: value == 0
                        ? Colors.grey[200]
                        : (isMax
                            ? const Color(0xFFD4A04A)
                            : const Color(0xFF3E2723)),
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4)),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 12,
                  child: Text(
                    labels[index],
                    style: TextStyle(fontSize: 8, color: Colors.grey[500]),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.playfairDisplay(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF3E2723),
      ),
    );
  }

  Widget _buildBestSellers(List<MenuSalesData> bestSellers) {
    final medals = ['\u{1F947}', '\u{1F948}', '\u{1F949}'];
    return Container(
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
        children: List.generate(bestSellers.length, (index) {
          final item = bestSellers[index];
          final isLast = index == bestSellers.length - 1;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Text(medals[math.min(index, medals.length - 1)],
                          style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nama,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF3E2723),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.quantity} pcs terjual',
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        Formatters.currency(item.revenue),
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFD4A04A),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast) Divider(height: 1, color: Colors.grey[100]),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCategoryCard(List<CategorySalesData> categories) {
    final maxRevenue =
        categories.fold<int>(0, (m, c) => math.max(m, c.revenue));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (final category in categories)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E2723).withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_categoryIcon(category.nama),
                        color: const Color(0xFF3E2723), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                category.nama,
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF3E2723),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${category.quantity} pcs',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _buildProgressBar(
                          maxRevenue == 0 ? 0 : category.revenue / maxRevenue,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    Formatters.currency(category.revenue),
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFD4A04A),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(List<PaymentSalesData> payments) {
    final maxRevenue = payments.fold<int>(0, (m, p) => math.max(m, p.revenue));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (final payment in payments)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E2723).withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_paymentIcon(payment.method),
                        color: const Color(0xFF3E2723), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _paymentLabel(payment.method),
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF3E2723),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${payment.count} transaksi',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _buildProgressBar(
                          maxRevenue == 0 ? 0 : payment.revenue / maxRevenue,
                          color: const Color(0xFFD4A04A),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    Formatters.currency(payment.revenue),
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFD4A04A),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDiscountRefundCard(RecapData recap) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _MiniStatCard(
                  icon: Icons.percent_rounded,
                  label: 'Total Diskon',
                  value: '-${Formatters.currency(recap.totalDiscount)}',
                  color: const Color(0xFF3E2723),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStatCard(
                  icon: Icons.currency_exchange_rounded,
                  label: 'Total Refund',
                  value: '-${Formatters.currency(recap.totalRefund)}',
                  color: const Color(0xFFB71C1C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniStatCard(
                  icon: Icons.replay_rounded,
                  label: 'Refund Parsial',
                  value: '${recap.refundCount - recap.fullRefundCount} transaksi',
                  color: const Color(0xFFE65100),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStatCard(
                  icon: Icons.remove_circle_rounded,
                  label: 'Refund Penuh',
                  value: '${recap.fullRefundCount} transaksi',
                  color: const Color(0xFFC62828),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  Widget _buildProgressBar(double fraction,
      {Color color = const Color(0xFF3E2723)}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 6,
        child: Stack(
          children: [
            Container(color: Colors.grey[200]),
            FractionallySizedBox(
              widthFactor: fraction.clamp(0.0, 1.0),
              child: Container(color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSalesCard(MenuSalesData item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF3E2723).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.coffee_rounded,
                color: Color(0xFF3E2723), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF3E2723),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (item.kategori != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.kategori!,
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Icon(Icons.shopping_cart_outlined,
                        size: 12, color: Colors.grey[400]),
                    const SizedBox(width: 4),
                    Text(
                      '${item.quantity} pcs',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.receipt_outlined,
                        size: 12, color: Colors.grey[400]),
                    const SizedBox(width: 4),
                    Text(
                      '${item.transactionCount} transaksi',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            Formatters.currency(item.revenue),
            style: GoogleFonts.dmSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFD4A04A),
            ),
          ),
        ],
      ),
    );
  }

  String _paymentLabel(String method) {
    switch (method) {
      case 'Cash':
        return 'Tunai';
      default:
        return method;
    }
  }

  IconData _paymentIcon(String method) {
    switch (method) {
      case 'Cash':
        return Icons.payments_rounded;
      case 'QRIS':
        return Icons.qr_code_rounded;
      case 'Debit':
      case 'Credit':
        return Icons.credit_card_rounded;
      case 'Transfer':
        return Icons.account_balance_rounded;
      default:
        return Icons.smartphone_rounded;
    }
  }

  IconData _categoryIcon(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'minuman':
        return Icons.local_cafe_rounded;
      case 'makanan':
        return Icons.restaurant_rounded;
      case 'snack':
        return Icons.fastfood_rounded;
      case 'dessert':
        return Icons.cake_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bar_chart_rounded, size: 56, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text(
            'Belum ada data penjualan',
            style: GoogleFonts.dmSans(
              color: Colors.grey[500],
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Belum ada transaksi pada periode yang dipilih.',
            style: GoogleFonts.dmSans(
              color: Colors.grey[400],
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 56, color: Colors.red[300]),
          const SizedBox(height: 12),
          Text(
            'Gagal memuat data rekapitulasi.',
            style: GoogleFonts.dmSans(
              color: Colors.grey[600],
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => setState(() => _retryKey++),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                'Coba Lagi',
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _HeaderIconButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF3E2723),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 10,
              color: Colors.grey[500],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MiniStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF3E2723),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShiftsSection extends ConsumerWidget {
  final DateTime startDate;
  final DateTime endDate;

  const _ShiftsSection({
    required this.startDate,
    required this.endDate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(cashierShiftServiceProvider);
    final stream = service.getShiftsInPeriod(startDate, endDate);

    return StreamBuilder<List<CashierShift>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final shifts =
            snapshot.data!.where((s) => s.isClosed).toList();

        if (shifts.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rekap Shift',
              style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF3E2723),
              ),
            ),
            const SizedBox(height: 10),
            ...shifts.map((shift) => _buildShiftCard(context, shift)),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  Widget _buildShiftCard(BuildContext context, CashierShift shift) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ShiftDetailScreen(shift: shift),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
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
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E2723).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.event_note_rounded,
                      color: Color(0xFF3E2723), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shift.cashierName,
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF3E2723),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${DateFormat('HH:mm', 'id').format(shift.startTime)} - '
                        '${shift.endTime != null ? DateFormat('HH:mm', 'id').format(shift.endTime!) : '...'}'
                        '${shift.endTime != null ? ' (${shift.durationText})' : ''}',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.currency(shift.totalSales),
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFD4A04A),
                      ),
                    ),
                    Text(
                      '${shift.totalTransactions} transaksi',
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
