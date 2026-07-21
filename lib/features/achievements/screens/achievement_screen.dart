import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/achievement_model.dart';
import '../../gamification/models/gamification_model.dart';
import '../../../providers/achievement_provider.dart';

class AchievementScreen extends ConsumerWidget {
  const AchievementScreen({super.key});

  static const _kGreen = Color(0xFF1B3A2D);
  static const _kWhiteBg = Color(0xFFFFFFFF);
  static const _kPaper = Color(0xFFFFFBF5);
  static const _kInk = Color(0xFF1B3A2D);
  static const _kMuted = Color(0xFF9B8E85);
  static const _kGoldLight = Color(0xFFE6B875);
  static const _kGoldDark = Color(0xFF9A6E32);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achAsync = ref.watch(allAchievementsProvider);
    final userAchAsync = ref.watch(userAchievementsProvider);

    return Scaffold(
      backgroundColor: _kWhiteBg,
      appBar: AppBar(
        title: Text(
          'Pencapaian',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _kGreen,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: achAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: _kGreen)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (allAchievements) {
          return userAchAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: _kGreen)),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (myAchievements) {
              final unlockedIds = myAchievements
                  .where((u) => u.unlocked)
                  .map((u) => u.achievementId)
                  .toSet();
              final totalUnlocked = unlockedIds.length;

              return ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  _header(totalUnlocked, allAchievements.length),
                  const SizedBox(height: 24),
                  if (allAchievements.isEmpty)
                    _emptyState()
                  else
                    ...allAchievements.map((ach) {
                      final isUnlocked = unlockedIds.contains(ach.id);
                      final userAch = myAchievements.where((u) => u.achievementId == ach.id).firstOrNull;
                      return _achievementCard(ach, isUnlocked, userAch);
                    }),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _header(int unlocked, int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_kGreen, Color(0xFF2C5E49)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _kGreen.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events_rounded, color: _kGoldLight, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$unlocked / $total',
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'Pencapaian Terkunci',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          children: [
            Icon(Icons.emoji_events_outlined, color: _kMuted.withOpacity(0.4), size: 60),
            const SizedBox(height: 16),
            Text(
              'Belum ada pencapaian tersedia',
              style: GoogleFonts.poppins(color: _kMuted, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _achievementCard(AchievementModel ach, bool isUnlocked, UserAchievementModel? userAch) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kPaper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked ? _kGoldLight.withOpacity(0.4) : _kGreen.withOpacity(0.06),
          width: isUnlocked ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isUnlocked ? _kGoldLight.withOpacity(0.15) : _kGreen.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isUnlocked ? Icons.emoji_events_rounded : Icons.lock_outline,
              color: isUnlocked ? _kGoldDark : _kMuted,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ach.nama,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isUnlocked ? _kInk : _kMuted,
                  ),
                ),
                Text(
                  ach.deskripsi,
                  style: GoogleFonts.poppins(color: _kMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          if (isUnlocked)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _kGoldDark.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.stars_rounded, size: 12, color: _kGoldDark),
                  const SizedBox(width: 3),
                  Text(
                    '+${ach.rewardPoin}',
                    style: GoogleFonts.poppins(
                      color: _kGoldDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
