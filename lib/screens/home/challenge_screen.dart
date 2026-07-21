import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../features/challenges/models/challenge_model.dart';
import '../../providers/challenge_provider.dart';

const _kGreen      = Color(0xFF1B3A2D);
const _kWhiteBg    = Color(0xFFFFFFFF);
const _kPaper      = Color(0xFFFFFBF5);
const _kInk        = Color(0xFF1B3A2D);
const _kMuted      = Color(0xFF9B8E85);
const _kGoldLight  = Color(0xFFE6B875);
const _kGoldDark   = Color(0xFF9A6E32);

class ChallengeScreen extends ConsumerWidget {
  const ChallengeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: _kWhiteBg,
      appBar: AppBar(
        title: Text(
          'Challenge & Mission',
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
      body: const ChallengeView(),
    );
  }

}

class ChallengeView extends ConsumerWidget {
  const ChallengeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challengesAsync = ref.watch(allChallengesProvider);
    final progressAsync = ref.watch(challengeProgressProvider);

    return challengesAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: _kGreen),
      ),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (semuaChallenge) {
        final challengeAktif = semuaChallenge.where((c) => c.sedangBerlangsung).toList();
        final challengeBerakhir = semuaChallenge.where((c) => c.sudahBerakhir).toList();

        if (semuaChallenge.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.flag_outlined, color: _kMuted.withOpacity(0.4), size: 60),
                const SizedBox(height: 16),
                Text(
                  'Belum ada challenge saat ini',
                  style: GoogleFonts.poppins(color: _kMuted, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          );
        }

        return progressAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: _kGreen)),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (progressMap) {
            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_kGreen, Color(0xFF2C5E49)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _kGreen.withOpacity(0.15),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.stars_rounded, color: _kGoldLight, size: 40),
                      const SizedBox(height: 10),
                      Text(
                        'Selesaikan Challenge,\nDapat Bonus Poin!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                if (challengeAktif.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        'Challenge Aktif',
                        style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w800, color: _kInk),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...challengeAktif.map((c) {
                    final progress = progressMap[c.id];
                    return _ChallengeCard(challenge: c, progressData: progress);
                  }),
                  const SizedBox(height: 24),
                ],
                if (challengeBerakhir.isNotEmpty) ...[
                  Text(
                    'Challenge Berakhir',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: _kMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...challengeBerakhir.map((c) {
                    final progress = progressMap[c.id];
                    return _ChallengeCard(challenge: c, progressData: progress, berakhir: true);
                  }),
                ],
              ],
            );
          },
        );
      },
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final ChallengeModel challenge;
  final ChallengeProgressModel? progressData;
  final bool berakhir;

  const _ChallengeCard({
    required this.challenge,
    this.progressData,
    this.berakhir = false,
  });

  @override
  Widget build(BuildContext context) {
    final progressSaatIni = progressData?.progressValue ?? 0;
    final target = challenge.targetTransaksi;
    final selesai = progressData?.completed ?? false;
    final persentase = target > 0 ? (progressSaatIni / target).clamp(0.0, 1.0) : 0.0;

    return Opacity(
      opacity: berakhir && !selesai ? 0.55 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _kPaper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selesai ? Colors.green.withOpacity(0.3) : _kGreen.withOpacity(0.06),
            width: selesai ? 1.8 : 1.5,
          ),
          boxShadow: selesai ? [
            BoxShadow(
              color: Colors.green.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ] : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: selesai ? Colors.green.withOpacity(0.08) : _kGreen.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    selesai ? Icons.check_circle_rounded : Icons.outlined_flag_rounded,
                    color: selesai ? Colors.green.shade700 : _kGreen,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        challenge.judul,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: _kInk,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        challenge.deskripsi,
                        style: GoogleFonts.poppins(color: _kMuted, fontSize: 12, height: 1.3),
                      ),
                    ],
                  ),
                ),
                if (selesai) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.shade600,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'SELESAI',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progress: $progressSaatIni / $target transaksi',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _kInk.withOpacity(0.8),
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.stars_rounded, color: _kGoldDark, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '+${challenge.bonusPoin} Poin',
                      style: GoogleFonts.poppins(
                        color: _kGoldDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: persentase,
                backgroundColor: _kGreen.withOpacity(0.06),
                valueColor: AlwaysStoppedAnimation<Color>(
                  selesai ? Colors.green.shade600 : _kGoldLight,
                ),
                minHeight: 8,
              ),
            ),
            if (!berakhir && !selesai) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.access_time_rounded, size: 12, color: _kMuted.withOpacity(0.7)),
                  const SizedBox(width: 4),
                  Text(
                    'Berakhir dalam ${challenge.sisaHari} hari',
                    style: GoogleFonts.poppins(
                      color: _kMuted.withOpacity(0.8),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
