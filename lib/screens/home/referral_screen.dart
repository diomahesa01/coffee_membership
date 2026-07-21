import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';

// ─── Token Warna Premium (Diselaraskan dengan Tema Utama Aplikasi) ───
const _kGreen      = Color(0xFF1B3A2D); // Forest green utama
const _kWhiteBg    = Color(0xFFFFFFFF); // Latar belakang putih bersih
const _kPaper      = Color(0xFFFFFBF5); // Latar belakang kartu/form soft
const _kInk        = Color(0xFF1B3A2D); // Text utama gelap
const _kMuted      = Color(0xFF9B8E85); // Muted text brown-grey
const _kGoldLight  = Color(0xFFE6B875); // Emas terang premium
const _kGoldDark   = Color(0xFF9A6E32); // Emas gelap elegan

class ReferralScreen extends ConsumerWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Scaffold(
      backgroundColor: _kWhiteBg,
      appBar: AppBar(
        title: Text(
          'Referral Program',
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
      body: ref.watch(currentUserStreamProvider).when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: _kGreen),
        ),
        error: (e, _) => Center(
          child: Text(
            'Data tidak ditemukan',
            style: GoogleFonts.poppins(color: _kMuted),
          ),
        ),
        data: (user) {
          if (user == null) {
            return Center(
              child: Text(
                'Data tidak ditemukan',
                style: GoogleFonts.poppins(color: _kMuted),
              ),
            );
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ─── BANNER INFO DENGAN GRADASI EMAS PREMIUM ─────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_kGoldLight, _kGoldDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _kGoldDark.withOpacity(0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.people_alt_rounded, color: Colors.white, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        'Ajak Teman, Dapat Poin!',
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Bagikan kode referralmu dan dapatkan\n50 poin untuk setiap teman yang daftar!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ─── KODE REFERRAL KAMU ─────────────────────────────────────
                _buildSectionTitle('Kode Referral Kamu'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _kPaper,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _kGreen.withOpacity(0.08),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kode kamu:',
                              style: GoogleFonts.poppins(
                                color: _kMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.kodeReferral,
                              style: GoogleFonts.montserrat(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: _kGreen,
                                letterSpacing: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: user.kodeReferral));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Kode referral disalin! 📋', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                              backgroundColor: _kGreen,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: Text('Salin', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _kGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ─── STATISTIK REFERRAL (KARTU KEMBAR) ─────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        '${user.totalReferral}',
                        'Total Referral',
                        Icons.group_add_rounded,
                        const Color(0xFF6C5CE7), // Soft Purple
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _statCard(
                        '${user.totalReferral * 50}',
                        'Poin Didapat',
                        Icons.stars_rounded,
                        _kGoldDark,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // ─── CARA KERJA REFERRAL ────────────────────────────────────
                _buildSectionTitle('Cara Kerja Referral'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _kPaper,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _kGreen.withOpacity(0.05)),
                  ),
                  child: Column(
                    children: [
                      _langkahReferral(
                        Icons.share_rounded,
                        'Bagikan Kode',
                        'Salin dan bagikan kode referralmu ke teman',
                        const Color(0xFF54A0FF),
                      ),
                      _dividerLangkah(),
                      _langkahReferral(
                        Icons.person_add_alt_1_rounded,
                        'Teman Daftar',
                        'Teman daftar membership menggunakan kodemu',
                        Colors.green.shade600,
                      ),
                      _dividerLangkah(),
                      _langkahReferral(
                        Icons.workspace_premium_rounded,
                        'Dapat Poin',
                        'Kamu dapat +50 poin, teman dapat +25 poin bonus',
                        _kGoldDark,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ─── RIWAYAT REFERRAL DENGAN FIRESTORE STREAM ──────────────────
                _buildSectionTitle('Riwayat Referral'),
                const SizedBox(height: 12),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .collection('referral')
                      .orderBy('tanggal', descending: true)
                      .snapshots(),
                  builder: (context, refSnapshot) {
                    if (refSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(color: _kGreen),
                        ),
                      );
                    }

                    final riwayat = refSnapshot.data?.docs ?? [];

                    if (riwayat.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                        decoration: BoxDecoration(
                          color: _kPaper,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _kGreen.withOpacity(0.05)),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.people_outline_rounded, color: _kMuted.withOpacity(0.4), size: 48),
                              const SizedBox(height: 10),
                              Text(
                                'Belum ada yang pakai kode kamu',
                                style: GoogleFonts.poppins(color: _kMuted, fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Bagikan kode ke teman sekarang!',
                                style: GoogleFonts.poppins(
                                  color: _kGoldDark,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: riwayat.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final data = riwayat[index].data() as Map<String, dynamic>;
                        final tanggal = (data['tanggal'] as Timestamp?)?.toDate();
                        final tanggalStr = tanggal != null
                            ? '${tanggal.day}/${tanggal.month}/${tanggal.year}'
                            : '-';

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _kPaper,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _kGreen.withOpacity(0.06), width: 1.5),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(Icons.person_add_alt_1_rounded, color: Colors.green.shade700, size: 20),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['namaReferral'] ?? '-',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w700,
                                        color: _kInk,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tanggalStr,
                                      style: GoogleFonts.poppins(
                                        color: _kMuted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '+${data['bonusPoin']} Poin',
                                    style: GoogleFonts.poppins(
                                      color: Colors.green.shade700,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Berhasil',
                                      style: GoogleFonts.poppins(
                                        color: Colors.green.shade700,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w800, color: _kInk),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kPaper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kGreen.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w900,
              fontSize: 22,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(color: _kMuted, fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _langkahReferral(IconData icon, String judul, String deskripsi, Color warna) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: warna.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: warna, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judul,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: _kInk, fontSize: 13),
              ),
              const SizedBox(height: 1),
              Text(
                deskripsi,
                style: GoogleFonts.poppins(color: _kMuted, fontSize: 11, height: 1.3),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dividerLangkah() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Divider(height: 1, color: _kGreen.withOpacity(0.05)),
    );
  }
}