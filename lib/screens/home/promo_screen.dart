import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import '../../models/promo_model.dart';

class PromoScreen extends StatelessWidget {
  const PromoScreen({super.key});

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Diskon':
        return Icons.local_offer;
      case 'Menu Baru':
        return Icons.restaurant_menu;
      case 'Member':
        return Icons.card_membership;
      default:
        return Icons.campaign;
    }
  }

  Color _warnaKategori(String kategori) {
    switch (kategori) {
      case 'Diskon':
        return Colors.green;
      case 'Menu Baru':
        return Colors.orange;
      case 'Member':
        return Colors.purple;
      default:
        return Colors.brown;
    }
  }

  String _formatTanggal(DateTime tanggal) {
    const bulan = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${tanggal.day} ${bulan[tanggal.month]} ${tanggal.year}';
  }

  @override
  Widget build(BuildContext context) {
    final UserService userService = UserService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text('Promo & Event'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<List<PromoModel>>(
        stream: userService.getPromos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.brown),
            );
          }

          final semuaPromo = snapshot.data ?? [];
          final promoAktif =
              semuaPromo.where((p) => p.sedangBerlangsung).toList();
          final promoAkanDatang =
              semuaPromo.where((p) => p.akanDatang).toList();
          final promoBerakhir =
              semuaPromo.where((p) => p.sudahBerakhir).toList();

          if (semuaPromo.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.campaign_outlined, color: Colors.grey, size: 60),
                  SizedBox(height: 16),
                  Text('Belum ada promo saat ini',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (promoAktif.isNotEmpty) ...[
                const Text('🔥 Sedang Berlangsung',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...promoAktif.map((p) => _promoCard(p, true)),
                const SizedBox(height: 24),
              ],
              if (promoAkanDatang.isNotEmpty) ...[
                const Text('📅 Akan Datang',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...promoAkanDatang.map((p) => _promoCard(p, false)),
                const SizedBox(height: 24),
              ],
              if (promoBerakhir.isNotEmpty) ...[
                const Text(
                  'Sudah Berakhir',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                ...promoBerakhir.map((p) => _promoCard(p, false, berakhir: true)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _promoCard(PromoModel promo, bool aktif, {bool berakhir = false}) {
    final warna = _warnaKategori(promo.kategori);

    return Opacity(
      opacity: berakhir ? 0.5 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border:
              aktif ? Border.all(color: warna.withValues(alpha: 0.3)) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_ikonKategori(promo.kategori), color: warna),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          promo.judul,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      if (aktif)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'LIVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    promo.deskripsi,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_today,
                          size: 12, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Text(
                        '${_formatTanggal(promo.tanggalMulai)} - ${_formatTanggal(promo.tanggalSelesai)}',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}