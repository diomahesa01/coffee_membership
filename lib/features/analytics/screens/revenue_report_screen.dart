import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/analytics_service.dart';
import '../models/analytics_models.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';

class RevenueReportScreen extends ConsumerStatefulWidget {
  const RevenueReportScreen({super.key});

  @override
  ConsumerState<RevenueReportScreen> createState() => _RevenueReportScreenState();
}

class _RevenueReportScreenState extends ConsumerState<RevenueReportScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();
  RevenueReport? _report;
  List<DailyRevenuePoint> _dailyRevenue = [];
  bool _loading = true;
  String _period = '7';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final report = await _analyticsService.getRevenueReport();
      final daily = await _analyticsService.getDailyRevenue(int.parse(_period));
      setState(() {
        _report = report;
        _dailyRevenue = daily;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Revenue Report'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.date_range),
            onSelected: (value) {
              setState(() => _period = value);
              _loadData();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: '7', child: Text('Last 7 Days')),
              const PopupMenuItem(value: '14', child: Text('Last 14 Days')),
              const PopupMenuItem(value: '30', child: Text('Last 30 Days')),
            ],
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.md),
                children: [
                  _buildSummaryCards(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Revenue Trend'),
                  const SizedBox(height: AppSizes.sm),
                  _buildRevenueChart(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Daily Breakdown'),
                  const SizedBox(height: AppSizes.sm),
                  _buildDailyBreakdown(),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.ink,
          ),
    );
  }

  Widget _buildSummaryCards() {
    if (_report == null) return const SizedBox.shrink();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                'Daily Revenue',
                _formatRupiah(_report!.dailyRevenue),
                Icons.today,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                'Monthly Revenue',
                _formatRupiah(_report!.monthlyRevenue),
                Icons.date_range,
                AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                'Avg Order Value',
                _formatRupiah(_report!.averageOrderValue),
                Icons.shopping_cart,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                'Growth Rate',
                '${_report!.revenueGrowthPercent.toStringAsFixed(1)}%',
                Icons.trending_up,
                _report!.revenueGrowthPercent >= 0 ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
          ),
          Text(label, style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildRevenueChart() {
    if (_dailyRevenue.isEmpty) {
      return const Center(child: Text('No revenue data available'));
    }

    final maxRevenue = _dailyRevenue.fold<int>(0, (max, d) => d.revenue > max ? d.revenue : max);
    final chartHeight = 200.0;

    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_period-Day Revenue',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  _legendDot(Colors.green, 'Revenue'),
                  const SizedBox(width: 12),
                  _legendDot(Colors.blue, 'Orders'),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          SizedBox(
            height: chartHeight,
            child: CustomPaint(
              size: Size(MediaQuery.of(context).size.width - 64, chartHeight),
              painter: _RevenueChartPainter(
                points: _dailyRevenue,
                maxRevenue: maxRevenue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
      ],
    );
  }

  Widget _buildDailyBreakdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Row(
              children: [
                Expanded(child: Text('Date', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.bold))),
                Expanded(child: Text('Orders', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                Expanded(child: Text('Revenue', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.bold), textAlign: TextAlign.end)),
              ],
            ),
          ),
          const Divider(height: 1),
          ..._dailyRevenue.reversed.take(14).map((d) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${d.date.day}/${d.date.month}',
                        style: const TextStyle(color: AppColors.ink),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${d.orders}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.ink),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _formatRupiah(d.revenue),
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  String _formatRupiah(int amount) {
    final formatted = amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }
}

class _RevenueChartPainter extends CustomPainter {
  final List<DailyRevenuePoint> points;
  final int maxRevenue;

  _RevenueChartPainter({required this.points, required this.maxRevenue});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..color = Colors.green.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final dotPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    final stepX = size.width / (points.length - 1).clamp(1, points.length);
    final path = Path();
    final linePath = Path();

    for (int i = 0; i < points.length; i++) {
      final x = i * stepX;
      final yRatio = maxRevenue > 0 ? points[i].revenue / maxRevenue : 0.0;
      final y = size.height - (yRatio * (size.height - 20)) - 10;

      if (i == 0) {
        path.moveTo(x, size.height);
        path.lineTo(x, y);
        linePath.moveTo(x, y);
      } else {
        path.lineTo(x, y);
        linePath.lineTo(x, y);
      }

      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }

    path.lineTo((points.length - 1) * stepX, size.height);
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawPath(linePath, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
