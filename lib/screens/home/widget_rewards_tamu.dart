import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'guest_screen.dart';

class WidgetRewardsTamu extends ConsumerWidget {
  const WidgetRewardsTamu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: GuestScreen.kGreen,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── HEADER SECTION ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Raih Banyak Keuntungan Menarik', style: GoogleFonts.dmSans(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('Membership Rewards', style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                ],
              ),
            ),

            // ─── CONTENT AREA (CREAM CONTAINER) ──────────────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: GuestScreen.kCream, 
                  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                ),
                child: Stack(
                  children: [
                    // Scroll View Konten Utama
                    ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 110), // Padding bawah ekstra agar tidak tertutup Sticky Button
                      children: [
                        _buildWelcomeBanner(context),
                        const SizedBox(height: 28),
                        _buildTierBenefitsPreview(),
                        const SizedBox(height: 28),
                        _buildLockedRewardsCatalog(context),
                      ],
                    ),

                    // Sticky Floating Button Premium di Bagian Bawah
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 24,
                      child: _buildStickyCTA(context),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // ─── 1. WELCOME REWARD BANNER ──────────────────────────────────────────
  Widget _buildWelcomeBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GuestScreen.kCaramel,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: GuestScreen.kCaramel.withValues(alpha: 0.25), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.card_giftcard_rounded, color: GuestScreen.kCaramel, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Hadiah Selamat Datang!", style: GoogleFonts.playfairDisplay(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
                const SizedBox(height: 2),
                Text("Klaim voucher kopi gratis & diskon khusus setelah pendaftaran pertamamu.", style: GoogleFonts.dmSans(color: Colors.white.withValues(alpha: 0.85), fontSize: 12, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── 2. TIER BENEFITS PREVIEW ──────────────────────────────────────────
  Widget _buildTierBenefitsPreview() {
    final tiers = [
      {'nama': 'Bronze', 'poin': '0 - 499 Poin', 'warna': const Color.fromARGB(255, 98, 56, 28)},
      {'nama': 'Silver', 'poin': '500 Poin', 'warna': Colors.grey.shade400},
      {'nama': 'Gold', 'poin': '1500 Poin',  'warna': Colors.amber.shade600},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Tingkatan Membership", style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w800, color: GuestScreen.kInk)),
        const SizedBox(height: 12),
        SizedBox(
          height: 105,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: tiers.length,
            itemBuilder: (context, index) {
              final tier = tiers[index];
              return Container(
                width: 170,
                margin: const EdgeInsets.only(right: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: GuestScreen.kPaper,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield_rounded, color: tier['warna'] as Color, size: 18),
                        const SizedBox(width: 6),
                        Text(tier['nama'] as String, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w800, color: GuestScreen.kInk, fontSize: 14)),
                      ],
                    ),
                    const Spacer(),
                    Text(tier['poin'] as String, style: GoogleFonts.dmSans(fontSize: 10, color: GuestScreen.kCaramel, fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            },
          ),
        )
      ],
    );
  }

  // ─── 3. LOCKED REWARDS CATALOG ──────────────────────────────────────────
  Widget _buildLockedRewardsCatalog(BuildContext context) {
    final mockRewards = [
      {'nama': 'Free Premium Café Latte', 'poin': '120 Poin', 'gambar': 'https://images.unsplash.com/photo-1541167760496-1628856ab772?q=80&w=200&auto=format&fit=crop'},
      {'nama': 'Free Almond Croissant', 'poin': '150 Poin', 'gambar': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?q=80&w=200&auto=format&fit=crop'},
      {'nama': 'Eksklusif Ceramic Tumbler', 'poin': '800 Poin', 'gambar': 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?q=80&w=200&auto=format&fit=crop'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Katalog Tukar Poin", style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w800, color: GuestScreen.kInk)),
        const SizedBox(height: 12),
        ...mockRewards.map((item) => Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: GuestScreen.kPaper,
            borderRadius: BorderRadius.circular(20),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(10),
            leading: Container(
              width: 65, height: 65,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Opacity(
                  opacity: 0.5,
                  child: Image.network(item['gambar']!, fit: BoxFit.cover),
                ),
              ),
            ),
            title: Text(item['nama']!, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w800, fontSize: 14, color: GuestScreen.kInk)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(item['poin']!, style: GoogleFonts.dmSans(color: GuestScreen.kGreen, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.lock_rounded, color: Colors.grey, size: 20),
              onPressed: () {
                GuestScreen.tampilkanLoginSheet(context, pesanKhusus: 'Fitur penukaran item terkunci. Yuk masuk ke akun kamu terlebih dahulu!');
              },
            ),
          ),
        )),
      ],
    );
  }

  // ─── 4. STICKY PREMIUM CTA BUTTON ──────────────────────────────────────
  Widget _buildStickyCTA(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(color: GuestScreen.kGreen.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          GuestScreen.tampilkanLoginSheet(context, pesanKhusus: 'Daftar membership sekarang untuk mulai mengklaim reward eksklusif kamu!');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: GuestScreen.kGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.stars_rounded, color: Colors.amber, size: 22),
            const SizedBox(width: 10),
            Text(
              'Gabung Membership — Gratis',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.2),
            ),
          ],
        ),
      ),
    );
  }
}