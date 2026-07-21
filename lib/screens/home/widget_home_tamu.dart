import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'guest_screen.dart';
import 'login_screen.dart';
import 'components/widget_slideshow.dart';
import 'aktivasi_membership_screen.dart'; // Import halaman AktivasiMembershipScreen

class WidgetHomeTamu extends ConsumerWidget {
  const WidgetHomeTamu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── HEADER SECTION WITH LOGIN BUTTON ────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 24, 26, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Selamat Datang',
                                  style: GoogleFonts.dmSans(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  '👋',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Coffee Membership',
                              style: GoogleFonts.playfairDisplay(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Aesthetic Outlined Login Button
                      OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                        ),
                        child: Text(
                          'Login',
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // ─── AESTHETIC GUEST CARD (PREMIUM GOLD CHIPS) ───────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: GestureDetector(
                    onTap: () {
                      // Langsung navigasi ke Halaman Aktivasi Membership
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const AktivasiMembershipScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height: 210,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFF7E1D7), // Soft Champagne Ivory
                            Color(0xFFE5B382), // Luxury Warm Gold
                            Color(0xFFC8854A), // Rich Caramel Accent
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 25,
                            offset: const Offset(0, 12),
                          ),
                          BoxShadow(
                            color: const Color(
                              0xFFC8854A,
                            ).withValues(alpha: 0.25),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Efek Dekorasi Geometris Abstrak Melengkung
                          Positioned(
                            right: -40,
                            bottom: -45,
                            child: Container(
                              width: 180,
                              height: 180,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  width: 2,
                                ),
                                color: Colors.white.withValues(alpha: 0.04),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 20,
                            bottom: -10,
                            child: Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          // Konten di Dalam Kartu
                          Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF1B3827,
                                        ).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      child: Text(
                                        'GUEST PASS',
                                        style: GoogleFonts.dmSans(
                                          color: const Color(0xFF1B3827),
                                          letterSpacing: 2,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.qr_code_scanner_rounded,
                                      color: Color(0xFF1B3827),
                                      size: 26,
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  'Mulai Langkah Kopimu',
                                  style: GoogleFonts.playfairDisplay(
                                    color: const Color(0xFF1A0A00),
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      'Tap untuk daftar membership & klaim rewards',
                                      style: GoogleFonts.dmSans(
                                        color: const Color(
                                          0xFF1A0A00,
                                        ).withValues(alpha: 0.7),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      color: Color(0xFF1A0A00),
                                      size: 14,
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
                ),

                const SizedBox(height: 32),
                const WidgetSlideshowTamu(),
                const SizedBox(height: 32),

                // ─── BOTTOM CONTENT AREA (CREAM CONTAINER) ───────────────────
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: GuestScreen.kCream,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(40),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 36, 24, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildActionBanner(context),
                      const SizedBox(height: 36),
                      _buildSectionTitle("Keuntungan Member"),
                      const SizedBox(height: 20),
                      _buildBenefitsGrid(),
                      const SizedBox(height: 36),
                      _buildSectionTitle("Promo Spesial Hari Ini"),
                      const SizedBox(height: 20),
                      _buildFeaturedPromo(context),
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.playfairDisplay(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: GuestScreen.kInk,
        letterSpacing: -0.2,
      ),
    );
  }

  Widget _buildActionBanner(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Langsung membuka Halaman Aktivasi Membership
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AktivasiMembershipScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: GuestScreen.kCaramel.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: GuestScreen.kCaramel.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.stars_rounded,
                color: GuestScreen.kCaramel,
                size: 30,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Golden Tier Gift!",
                    style: GoogleFonts.dmSans(
                      color: GuestScreen.kInk,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Dapatkan instan 100 Poin setelah registrasi.",
                    style: GoogleFonts.dmSans(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: GuestScreen.kCaramel,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitsGrid() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _benefitItem(Icons.bolt_rounded, "Point        Instan"),
        _benefitItem(Icons.card_giftcard_rounded, "Tukar Produk"),
        _benefitItem(Icons.cake_rounded, "Birthday Reward"),
      ],
    );
  }

  Widget _benefitItem(IconData icon, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: GuestScreen.kGreen.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: GuestScreen.kGreen, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                color: GuestScreen.kInk,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedPromo(BuildContext context) {
    return Container(
      height: 135,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 115,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE6CCB2), Color(0xFFB07D62)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
            ),
            child: const Center(
              child: Icon(
                Icons.coffee_maker_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE85D04).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "PROMO",
                      style: GoogleFonts.dmSans(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFE85D04),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Beli 1 Gratis 1 Latte",
                    style: GoogleFonts.playfairDisplay(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: GuestScreen.kInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Mulai akhir pekanmu lebih hemat.",
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      // Langsung mengarahkan ke Halaman Aktivasi Membership
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const AktivasiMembershipScreen(),
                        ),
                      );
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Klaim Promo",
                          style: GoogleFonts.dmSans(
                            color: GuestScreen.kGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: GuestScreen.kGreen,
                          size: 10,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
