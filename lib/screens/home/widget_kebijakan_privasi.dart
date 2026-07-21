import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'guest_screen.dart';

class WidgetKebijakanPrivasi extends ConsumerWidget {
  const WidgetKebijakanPrivasi({super.key});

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
          'Kebijakan Privasi',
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
              'Perlindungan Data Anda',
              style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w800, color: GuestScreen.kInk),
            ),
            const SizedBox(height: 8),
            Text(
              'Kami berkomitmen penuh untuk menjaga keamanan data pribadi Anda dengan standar enkripsi yang aman.',
              style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey.shade600, height: 1.4),
            ),
            const SizedBox(height: 24),

            _buildExpansionRule(
              '1. Data yang Kami Kumpulkan',
              '• Data Profil: Nama, alamat email, nomor telepon aktif, dan tanggal lahir (untuk keperluan klaim reward ulang tahun).\n'
              '• Data Transaksi: Riwayat pemesanan kopi, jumlah penukaran poin, dan preferensi menu favorit Anda.',
            ),
            _buildExpansionRule(
              '2. Penggunaan Data',
              '• Mengelola akun membership dan memvalidasi perolehan poin penukaran.\n'
              '• Mengirimkan informasi promosi berkala, pembaruan menu baru, atau kupon khusus eksklusif member.',
            ),
            _buildExpansionRule(
              '3. Keamanan & Pihak Ketiga',
              '• ThinkCoffee menjamin data Anda tidak akan dijual atau disewakan kepada pihak eksternal manapun demi kepentingan iklan komersial.\n'
              '• Data hanya diteruskan ke mitra internal yang terintegrasi langsung dengan fungsionalitas aplikasi (seperti payment gateway untuk memproses transaksi digital).',
            ),
            _buildExpansionRule(
              '4. Hak Penghapusan Akun',
              '• Pengguna memiliki hak penuh untuk memperbarui profil mereka atau mengajukan penghapusan akun serta data pribadi secara permanen dari basis data kami melalui tim manajemen aplikasi.',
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