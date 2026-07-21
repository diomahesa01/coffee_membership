import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'guest_screen.dart';

class WidgetInfoKedaiTamu extends ConsumerWidget {
  const WidgetInfoKedaiTamu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // List URL Gambar Kedai Estetis (Menggunakan Unsplash Premium Placeholders)
    final List<String> fotoKedai = [
      'https://images.unsplash.com/photo-1554118811-1e0d58224f24?q=80&w=600&auto=format&fit=crop', // Interior Utama
      'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?q=80&w=600&auto=format&fit=crop', // Barista & Coffee Bar
      'https://images.unsplash.com/photo-1498804103079-a6351b050096?q=80&w=600&auto=format&fit=crop', // Outdoor Cozy Space
    ];

    return Scaffold(
      backgroundColor: GuestScreen.kGreen,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── HEADER SECTION ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hubungi & Kunjungi Kedai Kami', 
                    style: GoogleFonts.dmSans(color: Colors.white.withValues(alpha: 0.6), fontSize: 13, letterSpacing: 0.5)),
                  const SizedBox(height: 6),
                  Text('Informasi Kedai', 
                    style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                ],
              ),
            ),

            // ─── CONTENT AREA (CREAM CONTAINER) ──────────────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: GuestScreen.kCream, 
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40))
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── BAGIAN FOTO KEDAI (AESTHETIC GALLERY) ─────────────
                      Text('Suasana Kedai', 
                        style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w800, color: GuestScreen.kInk)),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: fotoKedai.length,
                          itemBuilder: (context, index) {
                            return Container(
                              width: 290,
                              margin: const EdgeInsets.only(right: 16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Image.network(
                                  fotoKedai[index],
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      color: Colors.grey.shade200,
                                      child: const Center(
                                        child: CircularProgressIndicator(color: GuestScreen.kGreen),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 36),

                      // ─── DETAIL INFORMASI KEDAI CARD ───────────────────────
                      Text('Detail Lokasi & Sosial Media', 
                        style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w800, color: GuestScreen.kInk)),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: GuestScreen.kPaper, 
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow(
                              icon: Icons.location_on_rounded,
                              iconColor: GuestScreen.kCaramel,
                              title: 'ThinkCoffee HQ',
                              subtitle: 'Jl. Senopati No. 45, Kebayoran Baru, Jakarta Selatan',
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(height: 1, color: Color(0xFFE6E1DA)),
                            ),
                            _buildInfoRow(
                              icon: Icons.access_time_filled_rounded,
                              iconColor: GuestScreen.kGreen,
                              title: 'Jam Operasional',
                              subtitle: '08.00 - 23.00 WIB (Setiap Hari)',
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(height: 1, color: Color(0xFFE6E1DA)),
                            ),
                            _buildInfoRow(
                              icon: Icons.camera_alt_rounded,
                              iconColor: const Color(0xFFE1306C), // Warna resmi Instagram (Insta Pink)
                              title: 'Instagram',
                              subtitle: '@thinkcoffee.id',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon, 
    required Color iconColor, 
    required String title, 
    required String subtitle
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.dmSans(fontWeight: FontWeight.w800, color: GuestScreen.kInk, fontSize: 15)),
              const SizedBox(height: 4),
              Text(subtitle, style: GoogleFonts.dmSans(color: Colors.grey.shade600, fontSize: 13, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}