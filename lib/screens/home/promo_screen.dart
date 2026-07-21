import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/promo_model.dart';
import '../../providers/user_provider.dart';

// ─── Token Warna Premium (Diselaraskan dengan Tema Utama Aplikasi) ───
const _kGreen      = Color(0xFF1B3A2D);
const _kWhiteBg    = Color(0xFFFFFFFF);
const _kPaper      = Color(0xFFFFFBF5);
const _kInk        = Color(0xFF1B3A2D);
const _kMuted      = Color(0xFF9B8E85);
const _kGoldLight  = Color(0xFFE6B875);
const _kGoldDark   = Color(0xFF9A6E32);

class PromoScreen extends ConsumerWidget {
  const PromoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: _kWhiteBg,
      appBar: AppBar(
        title: Text(
          'Promo & Event',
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
      body: const PromoView(),
    );
  }
}

class PromoView extends ConsumerWidget {
  const PromoView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<List<PromoModel>>(
      stream: ref.read(userServiceProvider).getPromos(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: _kGreen),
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
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.campaign_outlined, color: _kMuted.withOpacity(0.4), size: 60),
                const SizedBox(height: 16),
                Text(
                  'Belum ada promo saat ini',
                  style: GoogleFonts.poppins(color: _kMuted, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          );
        }

        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          children: [
            if (promoAktif.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    'Sedang Berlangsung',
                    style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w800, color: _kInk),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...promoAktif.map((p) => _PromoCard(promo: p, aktif: true)),
              const SizedBox(height: 24),
            ],

            if (promoAkanDatang.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, color: _kGoldDark, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Akan Datang',
                    style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w800, color: _kInk),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...promoAkanDatang.map((p) => _PromoCard(promo: p, aktif: false)),
              const SizedBox(height: 24),
            ],

            if (promoBerakhir.isNotEmpty) ...[
              Text(
                'Sudah Berakhir',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _kMuted,
                ),
              ),
              const SizedBox(height: 14),
              ...promoBerakhir.map((p) => _PromoCard(promo: p, aktif: false, berakhir: true)),
            ],
          ],
        );
      },
    );
  }
}

IconData _ikonKategori(String kategori) {
  switch (kategori) {
    case 'Diskon':
      return Icons.local_offer_rounded;
    case 'Menu Baru':
      return Icons.restaurant_menu_rounded;
    case 'Member':
      return Icons.card_membership_rounded;
    default:
      return Icons.campaign_rounded;
  }
}

Color _warnaKategori(String kategori) {
  switch (kategori) {
    case 'Diskon':
      return const Color(0xFFE57373);
    case 'Menu Baru':
      return _kGoldDark;
    case 'Member':
      return const Color(0xFF6C5CE7);
    default:
      return _kGreen;
  }
}

String _formatTanggal(DateTime tanggal) {
  const bulan = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  return '${tanggal.day} ${bulan[tanggal.month]} ${tanggal.year}';
}

void _showDetailPromo(BuildContext context, PromoModel promo) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.45,
      maxChildSize: 0.8,
      minChildSize: 0.3,
      expand: false,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _warnaKategori(promo.kategori).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_ikonKategori(promo.kategori),
                    color: _warnaKategori(promo.kategori), size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      promo.judul,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _kInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: promo.sedangBerlangsung
                                ? const Color(0xFFE57373).withOpacity(0.1)
                                : _kMuted.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            promo.sedangBerlangsung ? 'LIVE' : promo.status,
                            style: GoogleFonts.montserrat(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: promo.sedangBerlangsung
                                  ? const Color(0xFFE57373)
                                  : _kMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          promo.kategori,
                          style: GoogleFonts.poppins(
                              color: _kMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _detailRow(Icons.description_outlined, 'Deskripsi', promo.deskripsi),
          _detailRow(Icons.date_range, 'Periode',
              '${_formatTanggal(promo.tanggalMulai)} - ${_formatTanggal(promo.tanggalSelesai)}'),
          if (promo.syaratKetentuan.isNotEmpty)
            _detailRow(Icons.article_outlined, 'Syarat & Ketentuan',
                promo.syaratKetentuan),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}

Widget _detailRow(IconData icon, String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: _kMuted),
            const SizedBox(width: 8),
            Text(label,
                style: GoogleFonts.poppins(
                    color: _kMuted, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        Text(value,
            style: GoogleFonts.poppins(
                color: _kInk, fontSize: 13, height: 1.4)),
      ],
    ),
  );
}

class _PromoCard extends StatelessWidget {
  final PromoModel promo;
  final bool aktif;
  final bool berakhir;

  const _PromoCard({
    required this.promo,
    required this.aktif,
    this.berakhir = false,
  });

  @override
  Widget build(BuildContext context) {
    final warna = _warnaKategori(promo.kategori);

    return GestureDetector(
      onTap: () => _showDetailPromo(context, promo),
      child: Opacity(
        opacity: berakhir ? 0.55 : 1,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _kPaper,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: aktif ? warna.withOpacity(0.3) : _kGreen.withOpacity(0.06),
              width: aktif ? 1.8 : 1.5,
            ),
            boxShadow: aktif ? [
              BoxShadow(
                color: warna.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ] : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: warna.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_ikonKategori(promo.kategori), color: warna, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            promo.judul,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700, 
                            fontSize: 14,
                            color: _kInk,
                            height: 1.2
                          ),
                        ),
                      ),
                      if (aktif) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE57373),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'LIVE',
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    promo.deskripsi,
                    style: GoogleFonts.poppins(color: _kMuted, fontSize: 12, height: 1.3),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.date_range_rounded, size: 13, color: _kMuted.withOpacity(0.7)),
                      const SizedBox(width: 6),
                      Text(
                        '${_formatTanggal(promo.tanggalMulai)} - ${_formatTanggal(promo.tanggalSelesai)}',
                        style: GoogleFonts.poppins(
                          color: _kMuted.withOpacity(0.8), 
                          fontSize: 11,
                          fontWeight: FontWeight.w500
                        ),
                      ),
                    ],
                  ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

