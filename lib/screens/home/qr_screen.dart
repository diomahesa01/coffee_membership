import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/user_service.dart';
import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import 'qr_scanner_screen.dart';

// ─── Token Warna Konsisten (Diselaraskan dengan Putih Bersih Home Screen) ───
const _kGreen   = Color(0xFF1B3A2D); // Forest green utama
const _kCaramel = Color(0xFFC9967A); // Rose gold / Caramel accent
const _kWhiteBg = Color(0xFFFFFFFF); // Latar belakang putih bersih
const _kPaper   = Color(0xFFFFFBF5); // Card background bersih
const _kInk     = Color(0xFF1B3A2D); // Text utama gelap
const _kMuted   = Color(0xFF9B8E85); // Muted text brown-grey

// ─── Token Warna Emas Premium (Gold Gradient) ──────────────────────────────
const _kGoldLight = Color(0xFFE6B875); // Emas terang premium
const _kGoldDark  = Color(0xFF9A6E32); // Emas gelap elegan untuk kontras

class QrScreen extends ConsumerWidget {
  const QrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Scaffold(
      backgroundColor: _kWhiteBg,
      appBar: AppBar(
        title: Text(
          'MY ID CARD',
          style: GoogleFonts.montserrat(
            color: _kGreen,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _kGreen,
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

          final level = user.level;
          final qrData = 'COFFEE_MEMBER:${user.uid}:${user.kodeReferral}';

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, top: 16, bottom: 100),
              child: Column(
                children: [
                  const SizedBox(height: 10),

                  // ─── 1. KARTU MEMBERSHIP EMAS (GOLD PREMIUM) ──────────────────
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          _kGoldLight,
                          _kGoldDark,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _kGoldDark.withValues(alpha: 0.35),
                          blurRadius: 25,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: -40,
                          right: -40,
                          child: Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -20,
                          left: -20,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'THINK COFFEE RITUAL',
                                        style: GoogleFonts.montserrat(
                                          color: Colors.white.withValues(alpha: 0.75),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$level MEMBER',
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Icon(
                                    Icons.coffee_rounded,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 36),
                              Text(
                                user.nama.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.1),
                                      ),
                                    ),
                                    child: Text(
                                      'CODE: ${user.kodeReferral}',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.nfc_rounded,
                                    color: Colors.white.withValues(alpha: 0.35),
                                    size: 24,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ─── 2. CONTAINER QR CODE DENGAN BORDER HIJAU FOREST ─────────
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: _kPaper,
                      borderRadius: BorderRadius.circular(28),
                      // PENAMBAHAN: Border Hijau Forest yang mengitari container QR
                      border: Border.all(
                        color: _kGreen, 
                        width: 2.0, // Ketebalan garis border
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _kGreen.withValues(alpha: 0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        QrImageView(
                          data: qrData,
                          version: QrVersions.auto,
                          size: 180,
                          backgroundColor: Colors.transparent,
                          eyeStyle: const QrEyeStyle(
                            eyeShape: QrEyeShape.square,
                            color: _kGreen,
                          ),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: _kGreen,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'MEMBER QR CODE',
                          style: GoogleFonts.montserrat(
                            color: _kGreen, // Diubah ke _kGreen agar serasi dengan bordernya
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ─── 3. TOMBOL SCAN QR ──────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push<String>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const QrScannerScreen(),
                          ),
                        );

                        if (result != null && context.mounted) {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              title: Text(
                                'Hasil Scan',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  color: _kGreen,
                                ),
                              ),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'QR Code berhasil dipindai:',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: _kMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: _kPaper,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      result,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: _kGreen,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text(
                                    'Tutup',
                                    style: GoogleFonts.poppins(
                                      color: _kGreen,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.qr_code_scanner_rounded,
                          size: 22),
                      label: Text(
                        'Scan QR Code',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ─── 4. RINGKASAN POIN & LEVEL ─────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          '${user.poin}',
                          'Total Poin',
                          Icons.stars_rounded,
                          Colors.amber.shade700,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _infoCard(
                          level,
                          'Level Member',
                          Icons.workspace_premium_rounded,
                          _kGoldDark,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ─── 5. PANDUAN PENGGUNAAN ─────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _kPaper,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: _kGreen.withValues(alpha: 0.04),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, color: _kGreen, size: 22),
                            const SizedBox(width: 10),
                            Text(
                              'Cara Penggunaan',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: _kInk,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _caraPenggunaan('1', 'Tunjukkan QR Code ini ke Barista Think Coffee.'),
                        _caraPenggunaan('2', 'Barista akan melakukan scan untuk verifikasi ritual member.'),
                        _caraPenggunaan('3', 'Nikmati akumulasi poin & diskon member otomatis.'),
                        _caraPenggunaan('4', 'Poin transaksi akan langsung ditambahkan ke saldo akun Anda.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _infoCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kPaper,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: _kInk,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: _kMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _caraPenggunaan(String nomor, String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.only(top: 2),
            decoration: const BoxDecoration(
              color: _kGreen,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                nomor,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              teks,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: _kInk.withValues(alpha: 0.85),
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}