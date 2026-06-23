import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  String _formatRupiah(int angka) {
    final result = angka.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $result';
  }

  @override
  Widget build(BuildContext context) {
    final AdminService adminService = AdminService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: FutureBuilder<Map<String, dynamic>>(
        future: adminService.getStatistik(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.brown),
            );
          }

          final data = snapshot.data ?? {};

          return RefreshIndicator(
            onRefresh: () async {
              (context as Element).markNeedsBuild();
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [

                /// HEADER
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.brown.shade800,
                        Colors.brown.shade600
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.admin_panel_settings,
                              color: Colors.white, size: 28),
                          SizedBox(width: 10),
                          Text(
                            'Selamat Datang, Admin!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Kelola data membership dari sini',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Statistik Keseluruhan',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                /// STAT CARDS ROW 1
                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        '${data['totalAkun'] ?? 0}',
                        'Total Akun',
                        Icons.person,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        '${data['totalMember'] ?? 0}',
                        'Total Member',
                        Icons.card_membership,
                        Colors.brown,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                /// STAT CARDS ROW 2
                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        '${data['totalPoin'] ?? 0}',
                        'Total Poin',
                        Icons.stars,
                        Colors.amber,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        _formatRupiah(data['totalTransaksi'] ?? 0),
                        'Total Transaksi',
                        Icons.receipt_long,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                /// STAT CARDS ROW 3
                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        '${data['promoAktif'] ?? 0}',
                        'Promo Aktif',
                        Icons.campaign,
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        '${data['challengeAktif'] ?? 0}',
                        'Challenge Aktif',
                        Icons.flag,
                        Colors.purple,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Panduan Cepat',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                _panduanCard(
                  Icons.people,
                  'Kelola Member',
                  'Lihat daftar member, detail profil, dan tambah poin manual',
                  Colors.blue,
                ),
                const SizedBox(height: 10),
                _panduanCard(
                  Icons.campaign,
                  'Kelola Promo',
                  'Tambah, edit, hapus, dan aktifkan/nonaktifkan promo',
                  Colors.orange,
                ),
                const SizedBox(height: 10),
                _panduanCard(
                  Icons.flag,
                  'Kelola Challenge',
                  'Buat challenge baru dengan target transaksi dan bonus poin',
                  Colors.purple,
                ),
                const SizedBox(height: 10),
                _panduanCard(
                  Icons.card_giftcard,
                  'Kelola Reward',
                  'Tambah reward baru yang bisa ditukar member dengan poin',
                  Colors.green,
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(
      String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withValues(alpha: 0.08), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _panduanCard(
      IconData icon, String judul, String deskripsi, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(deskripsi,
                    style: const TextStyle(
                        color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}