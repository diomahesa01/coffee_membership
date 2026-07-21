import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'guest_screen.dart';

class WidgetSyaratKetentuan extends ConsumerWidget {
  const WidgetSyaratKetentuan({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: GuestScreen.kGreen,
      appBar: AppBar(
        backgroundColor: GuestScreen.kGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Syarat & Ketentuan',
          style: GoogleFonts.playfairDisplay(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 12),
        decoration: const BoxDecoration(
          color: GuestScreen.kCream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
        ),
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Ketentuan Penggunaan Aplikasi',
              style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w800, color: GuestScreen.kInk),
            ),
            const SizedBox(height: 8),
            Text(
              'Terakhir diperbarui: Juli 2026. Harap baca ketentuan ini secara saksama sebelum menggunakan aplikasi ThinkCoffee.',
              style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey.shade600, height: 1.4),
            ),
            const SizedBox(height: 24),

            _buildExpansionRule(
              '1. Ketentuan Akun & Keanggotaan',
              '• Pengguna wajib memberikan data yang valid dan akurat saat melakukan pendaftaran membership.\n'
              '• Satu pengguna hanya diperbolehkan memiliki 1 (satu) akun resmi.\n'
              '• Pengguna bertanggung jawab penuh atas keamanan kata sandi dan seluruh aktivitas yang terjadi di dalam akun pribadi.',
            ),
            _buildExpansionRule(
              '2. Sistem Poin & Rewards',
              '• Setiap kelipatan transaksi Rp10.000 akan mendapatkan 1 ThinkPoint.\n'
              '• Poin yang terkumpul tidak dapat diuangkan, tidak dapat ditransfer antar-akun, dan memiliki masa kedaluwarsa 1 tahun sejak poin didapatkan.\n'
              '• Manajemen ThinkCoffee berhak mengubah skema perolehan poin atau isi katalog hadiah sewaktu-waktu.',
            ),
            _buildExpansionRule(
              '3. Penggunaan Voucher & Promo',
              '• Voucher selamat datang atau voucher Friday Deals hanya berlaku sesuai masa aktif yang tertera dan tidak dapat diperpanjang.\n'
              '• Penggunaan voucher tidak dapat digabungkan dengan promo berjalan lainnya di kedai fisik.',
            ),
            _buildExpansionRule(
              '4. Sanksi & Pemblokiran',
              '• ThinkCoffee berhak memblokir atau menghapus akun member secara sepihak jika ditemukan indikasi kecurangan, manipulasi sistem, atau pembuatan kloning akun demi memanipulasi voucher pengguna baru.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpansionRule(String title, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: GuestScreen.kPaper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: GuestScreen.kCaramel,
          collapsedIconColor: Colors.grey.shade400,
          title: Text(
            title,
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w800, fontSize: 14, color: GuestScreen.kInk),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                content,
                style: GoogleFonts.dmSans(fontSize: 13, color: Colors.grey.shade700, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}