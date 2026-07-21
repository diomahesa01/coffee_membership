import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../providers/ai_provider.dart';
import '../models/ai_insights_models.dart';

class AIInsightsScreen extends ConsumerStatefulWidget {
  const AIInsightsScreen({super.key});

  @override
  ConsumerState<AIInsightsScreen> createState() => _AIInsightsScreenState();
}

class _AIInsightsScreenState extends ConsumerState<AIInsightsScreen> {
  List<BusinessInsight>? _insights;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final insights = await ref.read(aiInsightsServiceProvider).getBusinessInsights();
    if (mounted) setState(() { _insights = insights; _loading = false; });
  }

  Color _severityColor(double severity) {
    if (severity >= 0.7) return const Color(0xFFFF3B30);
    if (severity >= 0.4) return const Color(0xFFFF9500);
    return const Color(0xFF34C759);
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'warning': return Icons.warning_amber_rounded;
      case 'opportunity': return Icons.trending_up_rounded;
      case 'info': return Icons.info_outline_rounded;
      default: return Icons.lightbulb_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _insights == null || _insights!.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 100),
                      Center(child: Text('Belum ada insight')),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _insights!.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('AI Business Insights',
                                  style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFF04383F))),
                              const SizedBox(height: 4),
                              Text('Rekomendasi cerdas berdasarkan data',
                                  style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF8E8E93))),
                            ],
                          ),
                        );
                      }
                      final insight = _insights![index - 1];
                      return _InsightCard(insight: insight, severityColor: _severityColor, typeIcon: _typeIcon);
                    },
                  ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final BusinessInsight insight;
  final Color Function(double) severityColor;
  final IconData Function(String) typeIcon;

  const _InsightCard({required this.insight, required this.severityColor, required this.typeIcon});

  @override
  Widget build(BuildContext context) {
    final color = severityColor(insight.severity);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(typeIcon(insight.type), color: color, size: 20),
        ),
        title: Text(insight.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: const Color(0xFF04383F))),
        subtitle: Text(insight.description, style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF8E8E93)), maxLines: 2),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF04383F).withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_outline, color: Color(0xFF04383F), size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(insight.recommendation,
                      style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF04383F))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
