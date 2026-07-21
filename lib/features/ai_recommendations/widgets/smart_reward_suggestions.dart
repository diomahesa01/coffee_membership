import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/user_model.dart';
import '../../../providers/ai_provider.dart';
import '../models/recommendation_models.dart';

class SmartRewardSuggestions extends ConsumerWidget {
  final UserModel user;
  const SmartRewardSuggestions({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<SmartRewardSuggestion>>(
      future: ref.read(smartRewardServiceProvider).getSuggestions(user),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }
        final suggestions = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Smart Rewards',
                style: GoogleFonts.montserrat(
                    fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF04383F))),
            const SizedBox(height: 4),
            Text('Rekomendasi reward terbaik untukmu',
                style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF8E8E93))),
            const SizedBox(height: 12),
            ...suggestions.map((s) => _SuggestionTile(suggestion: s)),
          ],
        );
      },
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  final SmartRewardSuggestion suggestion;
  const _SuggestionTile({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: suggestion.isAffordable
            ? Border.all(color: const Color(0xFFC9967A).withOpacity(0.3))
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (suggestion.isAffordable ? const Color(0xFFC9967A) : const Color(0xFF8E8E93)).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              suggestion.isAffordable ? Icons.redeem_rounded : Icons.lock_outline_rounded,
              color: suggestion.isAffordable ? const Color(0xFFC9967A) : const Color(0xFF8E8E93),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(suggestion.rewardName,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF04383F))),
                const SizedBox(height: 2),
                Text(suggestion.reason,
                    style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF8E8E93))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${suggestion.pointsRequired} poin',
                  style: GoogleFonts.poppins(
                      fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFFC9967A))),
              Text('${(suggestion.relevanceScore * 100).toStringAsFixed(0)}% match',
                  style: GoogleFonts.poppins(fontSize: 9, color: const Color(0xFF8E8E93))),
            ],
          ),
        ],
      ),
    );
  }
}
