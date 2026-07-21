import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/gamification_model.dart';
import '../services/gamification_service.dart';
import '../../../providers/gamification_provider.dart';

class GamificationScreen extends ConsumerWidget {
  const GamificationScreen({super.key});

  static const _kGreen = Color(0xFF1B3A2D);
  static const _kWhiteBg = Color(0xFFFFFFFF);
  static const _kPaper = Color(0xFFFFFBF5);
  static const _kInk = Color(0xFF1B3A2D);
  static const _kMuted = Color(0xFF9B8E85);
  static const _kGoldLight = Color(0xFFE6B875);
  static const _kGoldDark = Color(0xFF9A6E32);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.read(gamificationServiceProvider);
    final xpAsync = ref.watch(xpHistoryProvider);
    final streakAsync = ref.watch(streakProvider);

    return Scaffold(
      backgroundColor: _kWhiteBg,
      appBar: AppBar(
        title: Text(
          'Progres Saya',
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
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          _xpCard(ref),
          const SizedBox(height: 20),
          _streakCard(ref, service),
          const SizedBox(height: 20),
          _xpHistoryCard(ref),
        ],
      ),
    );
  }

  Widget _xpCard(WidgetRef ref) {
    final xpAsync = ref.watch(xpHistoryProvider);
    final xp = xpAsync.valueOrNull ?? [];
    final totalXp = xp.fold<int>(0, (sum, item) => sum + item.xp);
    final level = UserLevelModel.getLevelFromXp(totalXp);
    final xpForLevel = UserLevelModel.getXpForNextLevel(level);
    final xpCurrent = UserLevelModel.getXpForCurrentLevel(level);
    final progress = xpCurrent > 0
        ? ((totalXp - xpCurrent) / (xpForLevel - xpCurrent)).clamp(0.0, 1.0)
        : (totalXp / xpForLevel).clamp(0.0, 1.0);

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
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Level $level',
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'Experience Points',
                    style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$level',
                    style: GoogleFonts.montserrat(
                      color: _kGoldLight,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.15),
              valueColor: const AlwaysStoppedAnimation<Color>(_kGoldLight),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$totalXp XP',
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
              ),
              Text(
                '$xpForLevel XP',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _streakCard(WidgetRef ref, GamificationService service) {
    final streakAsync = ref.watch(streakProvider);
    final streak = streakAsync.valueOrNull;
    final currentStreak = streak?.currentStreak ?? 0;
    final longestStreak = streak?.longestStreak ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kPaper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kGreen.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Streak',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: _kInk,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: currentStreak > 0 ? Colors.orange.withOpacity(0.1) : _kMuted.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_fire_department_rounded, size: 14, color: Colors.orange),
                    const SizedBox(width: 4),
                    Text(
                      '$currentStreak hari',
                      style: GoogleFonts.poppins(
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (i) {
              final isActive = i < currentStreak;
              return Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isActive ? _kGoldLight : _kGreen.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isActive ? Icons.check : Icons.remove,
                  color: isActive ? Colors.white : _kMuted,
                  size: 18,
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terpanjang: $longestStreak hari',
                style: GoogleFonts.poppins(color: _kMuted, fontSize: 11),
              ),
              FutureBuilder<bool>(
                future: service.hasCheckedInToday(),
                builder: (context, checkSnapshot) {
                  final done = checkSnapshot.data ?? false;
                  return ElevatedButton.icon(
                    onPressed: done ? null : () {
                      service.checkInDaily();
                      ref.invalidate(streakProvider);
                    },
                    icon: Icon(done ? Icons.check_circle : Icons.login_rounded, size: 16),
                    label: Text(done ? 'Done' : 'Check In'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: done ? Colors.green : _kGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _xpHistoryCard(WidgetRef ref) {
    final xpAsync = ref.watch(xpHistoryProvider);
    final history = xpAsync.valueOrNull ?? [];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kPaper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kGreen.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Riwayat XP',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 12),
          if (history.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Belum ada riwayat XP',
                  style: GoogleFonts.poppins(color: _kMuted, fontSize: 12),
                ),
              ),
            )
          else
            ...history.take(10).map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _kGreen.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.stars_rounded, color: _kGoldDark, size: 16),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.deskripsi,
                          style: GoogleFonts.poppins(
                            color: _kInk,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        '+${item.xp} XP',
                        style: GoogleFonts.poppins(
                          color: _kGoldDark,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}
