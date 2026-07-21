import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import '../../features/loyalty/models/loyalty_tier_model.dart';

const Color _primaryDark = Color(0xFF04383F);
const Color _accent = Color(0xFFC9967A);
const Color _textMuted = Color(0xFF8E8E93);
const Color _fieldBg = Color(0xFFF2F2F7);
const Color _bgLight = Color(0xFFFFFFFF);

class InformasiTierScreen extends ConsumerWidget {
  const InformasiTierScreen({super.key});

  String _formatRupiah(int angka) {
    return 'Rp ${NumberFormat('#,###', 'id_ID').format(angka)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserStreamProvider);

    return Scaffold(
      backgroundColor: _bgLight,
      appBar: AppBar(
        title: Text(
          'Informasi Tier',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: _primaryDark,
          ),
        ),
        centerTitle: true,
        backgroundColor: _bgLight,
        elevation: 0,
        foregroundColor: _primaryDark,
      ),
      body: userAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: _primaryDark),
        ),
        error: (e, _) => Center(
          child: Text(
            'Terjadi kesalahan',
            style: GoogleFonts.poppins(color: _textMuted),
          ),
        ),
        data: (user) {
          if (user == null) {
            return Center(
              child: Text(
                'Silakan login',
                style: GoogleFonts.poppins(color: _textMuted),
              ),
            );
          }
          return _buildContent(user);
        },
      ),
    );
  }

  Widget _buildContent(UserModel user) {
    final totalSpending = user.totalTransaksi;
    final currentTierName = user.level;
    final currentTier = LoyaltyTierModel.getTier(totalSpending);
    final nextTierName = LoyaltyTierModel.getNextTierName(totalSpending);
    final nextThreshold = LoyaltyTierModel.getNextTierThreshold(totalSpending);
    final progress = LoyaltyTierModel.getProgress(totalSpending);
    final isMaxTier = currentTierName == 'Platinum';

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        // ── Current Tier Hero Card ──
        _buildCurrentTierCard(
          currentTier,
          currentTierName,
          totalSpending,
          progress,
          nextThreshold,
          nextTierName,
          isMaxTier,
          user.poin,
          user.totalReferral,
        ),
        const SizedBox(height: 28),

        // ── Section Title ──
        Text(
          'Semua Tingkatan',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: _primaryDark,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Capai tier yang lebih tinggi untuk mendapatkan lebih banyak keuntungan.',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: _textMuted,
          ),
        ),
        const SizedBox(height: 16),

        // ── All Tiers ──
        ...LoyaltyTierModel.tiers.map(
          (tier) => _buildTierCard(tier, currentTierName),
        ),
      ],
    );
  }

  Widget _buildCurrentTierCard(
    LoyaltyTierModel tier,
    String currentTierName,
    int totalSpending,
    double progress,
    int nextThreshold,
    String nextTierName,
    bool isMaxTier,
    int poin,
    int totalReferral,
  ) {
    final color = Color(int.parse(tier.colorHex));

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emoji_events_rounded,
                        color: Colors.white, size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentTierName,
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            tier.description,
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Tier Saat Ini',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!isMaxTier) ...[
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white.withOpacity(0.15),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Sisa ${_formatRupiah(nextThreshold - totalSpending)} lagi menuju $nextTierName',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.workspace_premium,
                          color: Color(0xFFFFD700), size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'Level tertinggi tercapai! 🏆',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMiniStat(
                        Icons.monetization_on_outlined,
                        _formatRupiah(totalSpending),
                        'Total Spending',
                      ),
                      _buildMiniStat(
                        Icons.stars_rounded,
                        '$poin',
                        'Poin',
                      ),
                      _buildMiniStat(
                        Icons.person_outline_rounded,
                        '$totalReferral',
                        'Referral',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.7), size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white.withOpacity(0.6),
            fontSize: 9,
          ),
        ),
      ],
    );
  }

  Widget _buildTierCard(LoyaltyTierModel tier, String currentTierName) {
    final color = Color(int.parse(tier.colorHex));
    final isCurrent = tier.name == currentTierName;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _bgLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrent ? color : _fieldBg,
          width: isCurrent ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.emoji_events_rounded,
                      color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tier.name,
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: color,
                        ),
                      ),
                      Text(
                        tier.description,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: _textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: Colors.white, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          'Aktif',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // Spending threshold
            Row(
              children: [
                Icon(Icons.trending_up_rounded,
                    size: 14, color: _textMuted),
                const SizedBox(width: 6),
                Text(
                  tier.name == 'Bronze'
                      ? 'Min. Rp0'
                      : 'Min. ${_formatRupiah(tier.minSpending)}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: _textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Benefits
            ...tier.benefits.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        size: 16, color: _accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        b,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: _primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
