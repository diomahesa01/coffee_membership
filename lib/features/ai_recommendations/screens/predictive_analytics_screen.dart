import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../providers/ai_provider.dart';
import '../models/ai_insights_models.dart';

class PredictiveAnalyticsScreen extends ConsumerStatefulWidget {
  const PredictiveAnalyticsScreen({super.key});

  @override
  ConsumerState<PredictiveAnalyticsScreen> createState() => _PredictiveAnalyticsScreenState();
}

class _PredictiveAnalyticsScreenState extends ConsumerState<PredictiveAnalyticsScreen> {
  List<ChurnPrediction>? _churnPredictions;
  RevenueForecast? _forecast;
  bool _loading = true;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      ref.read(aiInsightsServiceProvider).getChurnPredictions(),
      ref.read(aiInsightsServiceProvider).getRevenueForecast(),
    ]);
    if (mounted) {
      setState(() {
        _churnPredictions = results[0] as List<ChurnPrediction>;
        _forecast = results[1] as RevenueForecast;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Predictive Analytics',
                              style: GoogleFonts.montserrat(
                                  fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFF04383F))),
                          const SizedBox(height: 4),
                          Text('Prediksi dan forecasting berbasis data',
                              style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF8E8E93))),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _tabButton('Churn Prediction', 0),
                              const SizedBox(width: 8),
                              _tabButton('Revenue Forecast', 1),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_tabIndex == 0) ..._buildChurnTab(),
                  if (_tabIndex == 1) ..._buildForecastTab(),
                ],
              ),
            ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _tabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _tabIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF04383F) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF04383F).withOpacity(0.2)),
        ),
        child: Text(label,
            style: GoogleFonts.poppins(
                fontSize: 12, fontWeight: FontWeight.w600, color: selected ? Colors.white : const Color(0xFF04383F))),
      ),
    );
  }

  List<Widget> _buildChurnTab() {
    final widgets = <Widget>[];
    widgets.add(SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverToBoxAdapter(
        child: _buildSummaryCard(),
      ),
    ));
    widgets.add(SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final p = _churnPredictions![index];
            return _ChurnCard(prediction: p);
          },
          childCount: _churnPredictions!.length,
        ),
      ),
    ));
    return widgets;
  }

  List<Widget> _buildForecastTab() {
    if (_forecast == null) return [const SliverToBoxAdapter(child: SizedBox())];
    return [
      SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverToBoxAdapter(
          child: _ForecastCard(forecast: _forecast!),
        ),
      ),
    ];
  }

  Widget _buildSummaryCard() {
    final highRisk = _churnPredictions!.where((p) => p.riskLevel == 'High').length;
    final mediumRisk = _churnPredictions!.where((p) => p.riskLevel == 'Medium').length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _riskStat('High Risk', highRisk, const Color(0xFFFF3B30)),
              const SizedBox(width: 12),
              _riskStat('Medium Risk', mediumRisk, const Color(0xFFFF9500)),
              const SizedBox(width: 12),
              _riskStat('Total', _churnPredictions!.length, const Color(0xFF04383F)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _riskStat(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text('$count',
                style: GoogleFonts.montserrat(
                    fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF8E8E93))),
          ],
        ),
      ),
    );
  }
}

class _ChurnCard extends StatelessWidget {
  final ChurnPrediction prediction;
  const _ChurnCard({required this.prediction});

  Color _riskColor(String level) {
    switch (level) {
      case 'High': return const Color(0xFFFF3B30);
      case 'Medium': return const Color(0xFFFF9500);
      default: return const Color(0xFF34C759);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _riskColor(prediction.riskLevel);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(prediction.customerName,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF04383F))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(prediction.riskLevel,
                    style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _detail(Icons.timer_outlined, '${prediction.daysSinceLastVisit} hari'),
              const SizedBox(width: 12),
              _detail(Icons.analytics_outlined, '${(prediction.churnProbability * 100).toStringAsFixed(0)}%'),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF04383F).withOpacity(0.04),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, size: 12, color: const Color(0xFF04383F)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(prediction.suggestedAction,
                      style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF04383F))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detail(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF8E8E93)),
        const SizedBox(width: 4),
        Text(text, style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF8E8E93))),
      ],
    );
  }
}

class _ForecastCard extends StatelessWidget {
  final RevenueForecast forecast;
  const _ForecastCard({required this.forecast});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(Icons.trending_up, size: 40, color: Color(0xFF04383F)),
          const SizedBox(height: 12),
          Text('Revenue Forecast', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF04383F))),
          const SizedBox(height: 4),
          Text('Prediksi 30 hari ke depan', style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF8E8E93))),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF04383F).withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text('Predicted Revenue', style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF8E8E93))),
                const SizedBox(height: 4),
                Text('Rp ${forecast.predictedRevenue.toStringAsFixed(0)}',
                    style: GoogleFonts.montserrat(fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF04383F))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _rangeBox('Lower Bound', 'Rp ${forecast.lowerBound.toStringAsFixed(0)}', const Color(0xFFFF3B30)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _rangeBox('Upper Bound', 'Rp ${forecast.upperBound.toStringAsFixed(0)}', const Color(0xFF34C759)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF04383F).withOpacity(0.04),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.analytics, size: 14, color: const Color(0xFF04383F)),
                const SizedBox(width: 6),
                Text('Confidence Level: ${(forecast.confidenceLevel * 100).toStringAsFixed(0)}%',
                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF04383F))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rangeBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF8E8E93))),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
