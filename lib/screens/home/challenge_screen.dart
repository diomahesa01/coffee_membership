import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import '../../models/challenge_model.dart';

class ChallengeScreen extends StatelessWidget {
  const ChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final UserService userService = UserService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text('Challenge & Mission'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<List<ChallengeModel>>(
        stream: userService.getChallenges(),
        builder: (context, challengeSnapshot) {
          if (challengeSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.brown),
            );
          }

          final semuaChallenge = challengeSnapshot.data ?? [];
          final challengeAktif =
              semuaChallenge.where((c) => c.sedangBerlangsung).toList();
          final challengeBerakhir =
              semuaChallenge.where((c) => c.sudahBerakhir).toList();

          if (semuaChallenge.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flag_outlined, color: Colors.grey, size: 60),
                  SizedBox(height: 16),
                  Text('Belum ada challenge saat ini',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return StreamBuilder<Map<String, Map<String, dynamic>>>(
            stream: userService.getChallengeProgressMap(),
            builder: (context, progressSnapshot) {
              final progressMap = progressSnapshot.data ?? {};

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  /// BANNER INFO
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6F4E37), Color(0xFF8B5E3C)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.flag, color: Colors.white, size: 45),
                        const SizedBox(height: 10),
                        const Text(
                          'Selesaikan Challenge,\nDapat Bonus Poin!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (challengeAktif.isNotEmpty) ...[
                    const Text('🔥 Challenge Aktif',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...challengeAktif.map((c) {
                      final progress = progressMap[c.id];
                      return _challengeCard(c, progress);
                    }),
                    const SizedBox(height: 24),
                  ],

                  if (challengeBerakhir.isNotEmpty) ...[
                    const Text(
                      'Challenge Berakhir',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...challengeBerakhir.map((c) {
                      final progress = progressMap[c.id];
                      return _challengeCard(c, progress, berakhir: true);
                    }),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _challengeCard(
    ChallengeModel challenge,
    Map<String, dynamic>? progressData, {
    bool berakhir = false,
  }) {
    final progressSaatIni = progressData?['progress'] ?? 0;
    final target = challenge.targetTransaksi;
    final selesai = progressData?['selesai'] ?? false;
    final persentase =
        target > 0 ? (progressSaatIni / target).clamp(0.0, 1.0) : 0.0;

    return Opacity(
      opacity: berakhir && !selesai ? 0.5 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: selesai
              ? Border.all(color: Colors.green.withValues(alpha: 0.4))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: selesai
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.brown.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    selesai ? Icons.check_circle : Icons.flag,
                    color: selesai ? Colors.green : Colors.brown,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(challenge.judul,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(
                        challenge.deskripsi,
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (selesai)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'SELESAI',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progress: $progressSaatIni / $target transaksi',
                  style: const TextStyle(fontSize: 12),
                ),
                Row(
                  children: [
                    const Icon(Icons.stars, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '+${challenge.bonusPoin} poin',
                      style: const TextStyle(
                          color: Colors.brown,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: persentase,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                    selesai ? Colors.green : Colors.brown),
                minHeight: 8,
              ),
            ),
            if (!berakhir && !selesai) ...[
              const SizedBox(height: 8),
              Text(
                'Berakhir dalam ${challenge.sisaHari} hari',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }
}