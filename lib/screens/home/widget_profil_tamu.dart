import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'guest_screen.dart';
import 'widget_syarat_ketentuan.dart';
import 'widget_kebijakan_privasi.dart';

class WidgetProfilTamu extends ConsumerWidget {
  const WidgetProfilTamu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: GuestScreen.kGreen,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── HEADER: GUEST AVATAR ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 36),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Halo, Penikmat Kopi 👋', style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text('Akun Tamu (Belum Masuk)', style: GoogleFonts.dmSans(fontSize: 12, color: Colors.white.withValues(alpha: 0.6))),
                    ],
                  )
                ],
              ),
            ),

            // ─── CONTENT AREA (CREAM CONTAINER) ──────────────────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: GuestScreen.kCream,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                ),
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [
                    // 1. BANNER AJAKAN DAFTAR (CONVERSION CTA)
                    _buildRegisterCTA(context),
                    const SizedBox(height: 28),

                    // 2. KELOMPOK MENU: MEMBER ONLY (TERKUNCI)
                    _buildSectionTitle('Aktivitas Saya'),
                    const SizedBox(height: 12),
                    _buildMenuCard([
                      _buildMenuItem(context, Icons.history_rounded, 'Riwayat Transaksi', isLocked: true),
                      _buildMenuItem(context, Icons.pin_drop_rounded, 'Alamat Tersimpan', isLocked: true),
                      _buildMenuItem(context, Icons.payment_rounded, 'Metode Pembayaran', isLocked: true),
                    ]),
                    const SizedBox(height: 28),

                    // 3. KELOMPOK MENU: UMUM & BANTUAN (BISA DIAKSES)
                    _buildSectionTitle('Dukungan & Legal'),
                    const SizedBox(height: 12),
                    _buildMenuCard([
                      _buildMenuItem(context, Icons.description_rounded, 'Syarat & Ketentuan', isLocked: false),
                      _buildMenuItem(context, Icons.privacy_tip_rounded, 'Kebijakan Privasi', isLocked: false),
                    ]),
                    
                    // 4. APP VERSION INFO
                    const SizedBox(height: 40),
                    Center(
                      child: Text(
                        'ThinkCoffee v1.0.0\nMade with ❤️ for Coffee Lovers',
                        style: GoogleFonts.dmSans(fontSize: 11, color: Colors.grey.shade500, height: 1.5),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.w800, color: GuestScreen.kInk),
    );
  }

  // ─── BANNER DAFTAR MEMBERSHIP ──────────────────────────────────────────────
  Widget _buildRegisterCTA(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GuestScreen.kCaramel,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: GuestScreen.kCaramel.withValues(alpha: 0.2), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gabung Member Sekarang!', style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            'Dapatkan voucher gratis, kumpulkan poin transaksi, dan nikmati diskon khusus member tiap hari Jumat.',
            style: GoogleFonts.dmSans(color: Colors.white.withValues(alpha: 0.85), fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => GuestScreen.tampilkanLoginSheet(context, pesanKhusus: 'Yuk buat akun member dan nikmati pengalaman penuh aplikasi!'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: GuestScreen.kGreen,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text('Masuk / Daftar Akun', style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          )
        ],
      ),
    );
  }

  // ─── CONTAINER KELOMPOK MENU CARD ──────────────────────────────────────────
  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: GuestScreen.kPaper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(children: children),
    );
  }

  // ─── LIST ITEM MENU INDIVIDUAL ─────────────────────────────────────────────
  Widget _buildMenuItem(BuildContext context, IconData icon, String title, {required bool isLocked}) {
    return ListTile(
      onTap: () {
        if (isLocked) {
          GuestScreen.tampilkanLoginSheet(
            context,
            pesanKhusus: 'Fitur "$title" hanya tersedia untuk member tercatat. Yuk masuk ke akun kamu terlebih dahulu!',
          );
        } else {
          if (title == 'Syarat & Ketentuan') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const WidgetSyaratKetentuan()),
            );
          } else if (title == 'Kebijakan Privasi') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const WidgetKebijakanPrivasi()),
            );
          };
        }
      },
      leading: Icon(icon, color: isLocked ? Colors.grey.shade400 : GuestScreen.kGreen, size: 22),
      title: Text(
        title,
        style: GoogleFonts.dmSans(
          fontSize: 14, 
          fontWeight: FontWeight.w600,
          color: isLocked ? Colors.grey.shade400 : GuestScreen.kInk
        ),
      ),
      trailing: isLocked 
          ? Icon(Icons.lock_rounded, size: 16, color: Colors.grey.shade300)
          : Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey.shade400),
    );
  }
}