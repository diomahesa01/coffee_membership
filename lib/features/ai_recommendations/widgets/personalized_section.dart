import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/user_model.dart';
import '../../../providers/ai_provider.dart';
import '../models/recommendation_models.dart';

class PersonalizedSectionWidget extends ConsumerWidget {
  final UserModel user;
  const PersonalizedSectionWidget({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<PersonalizedSection>>(
      future: ref.read(recommendationEngineProvider).getPersonalizedHomeContent(user),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }
        final sections = snapshot.data!;
        return Column(
          children: sections.map((section) => _SectionCard(section: section)).toList(),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  final PersonalizedSection section;
  const _SectionCard({required this.section});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC9967A).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.auto_awesome, size: 14, color: Color(0xFFC9967A)),
                ),
                const SizedBox(width: 8),
                Text(section.title,
                    style: GoogleFonts.montserrat(
                        fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF04383F))),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(section.subtitle,
                style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF8E8E93))),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: section.items.length,
              itemBuilder: (context, index) {
                final item = section.items[index];
                return _RecommendationTile(item: item);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationTile extends StatelessWidget {
  final RecommendedItem item;
  const _RecommendationTile({required this.item});

  Color _typeColor(String type) {
    switch (type) {
      case 'promo': return const Color(0xFFC9967A);
      case 'reward': return const Color(0xFF04383F);
      case 'seasonal': return const Color(0xFF34C759);
      default: return const Color(0xFF8E8E93);
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'promo': return Icons.local_offer_rounded;
      case 'reward': return Icons.redeem_rounded;
      case 'seasonal': return Icons.event_rounded;
      default: return Icons.lightbulb_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _typeColor(item.type);
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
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
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_typeIcon(item.type), size: 16, color: color),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(item.type.toUpperCase(),
                    style: GoogleFonts.poppins(fontSize: 8, fontWeight: FontWeight.bold, color: color)),
              ),
            ],
          ),
          const Spacer(),
          Text(item.title,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF04383F)),
              maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(item.subtitle,
              style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF8E8E93)),
              maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
