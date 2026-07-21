import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../providers/ai_provider.dart';
import '../models/ai_insights_models.dart';

class SmartCampaignScreen extends ConsumerStatefulWidget {
  const SmartCampaignScreen({super.key});

  @override
  ConsumerState<SmartCampaignScreen> createState() => _SmartCampaignScreenState();
}

class _SmartCampaignScreenState extends ConsumerState<SmartCampaignScreen> {
  List<CampaignSuggestion>? _suggestions;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final suggestions = await ref.read(aiInsightsServiceProvider).getSmartCampaignSuggestions();
    if (mounted) setState(() { _suggestions = suggestions; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _suggestions == null || _suggestions!.isEmpty
                ? ListView(children: const [SizedBox(height: 100), Center(child: Text('Belum ada saran kampanye'))])
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _suggestions!.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Smart Campaign Engine',
                                  style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFF04383F))),
                              const SizedBox(height: 4),
                              Text('Saran kampanye berbasis AI',
                                  style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF8E8E93))),
                            ],
                          ),
                        );
                      }
                      final s = _suggestions![index - 1];
                      return _CampaignCard(suggestion: s);
                    },
                  ),
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  final CampaignSuggestion suggestion;
  const _CampaignCard({required this.suggestion});

  Color _effectivenessColor(double eff) {
    if (eff >= 0.5) return const Color(0xFF34C759);
    if (eff >= 0.3) return const Color(0xFFFF9500);
    return const Color(0xFFFF3B30);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF04383F).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.campaign_rounded, color: Color(0xFF04383F), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(suggestion.name,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF04383F))),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(suggestion.description,
              style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF8E8E93))),
          const SizedBox(height: 12),
          Row(
            children: [
              _chip(Icons.people, suggestion.targetSegment),
              const SizedBox(width: 6),
              _chip(Icons.visibility, '${suggestion.estimatedReach} reach'),
              const SizedBox(width: 6),
              _chip(Icons.card_giftcard, suggestion.rewardType),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Effectiveness',
                        style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF8E8E93))),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: suggestion.predictedEffectiveness,
                        backgroundColor: const Color(0xFFF2F2F7),
                        valueColor: AlwaysStoppedAnimation<Color>(
                            _effectivenessColor(suggestion.predictedEffectiveness)),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('${(suggestion.predictedEffectiveness * 100).toStringAsFixed(0)}%',
                        style: GoogleFonts.poppins(
                            fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF04383F))),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Est. Cost', style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF8E8E93))),
                  Text(_formatRupiah(suggestion.estimatedCost.toInt()),
                      style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF04383F))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF04383F).withOpacity(0.04),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, size: 14, color: Color(0xFF04383F)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(suggestion.rationale,
                      style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF04383F))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF04383F).withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFF04383F)),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF04383F))),
        ],
      ),
    );
  }
}

String _formatRupiah(int angka) {
  final result = angka.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
  return 'Rp $result';
}
