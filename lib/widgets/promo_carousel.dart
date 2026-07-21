import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Token Warna Premium Minimalist White ───────────────────────────────────
const Color _primaryDark = Color(0xFF04383F); // Teal Gelap
const Color _accent      = Color(0xFFC9967A); // Rose Gold
const Color _textMuted   = Color(0xFF8E8E93); // iOS Muted Gray

class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key});

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  final PageController _pageController = PageController(viewportFraction: 0.88);
  int _currentPage = 0;
  Timer? _autoPlayTimer;

  // Data Dummy untuk Banner Promo Premium Anda
  final List<Map<String, dynamic>> _banners = [
    {
      'tag': 'EXCLUSIVE',
      'title': 'Buy 1 Get 1 Free\nEvery Monday',
      'desc': 'Khusus pengguna premium membership.',
      'gradient': [Color(0xFF04383F), Color(0xFF0A515B)],
    },
    {
      'tag': 'NEW ARRIVAL',
      'title': 'Velvet Rose Gold\nLatte Series',
      'desc': 'Rasakan sentuhan rasa mewah floral terbaru.',
      'gradient': [Color(0xFFC9967A), Color(0xFFD6A78E)],
    },
    {
      'tag': 'LIMITED',
      'title': 'Double Points Weekend\nNo Minimum Purchase',
      'desc': 'Makin cepat naik ke Tier Gold & Platinum.',
      'gradient': [Color(0xFF1C1C1E), Color(0xFF2C2C2E)],
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  // Membuat carousel bergeser otomatis setiap 4 detik agar lebih hidup
  void _startAutoPlay() {
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        int nextPage = (_currentPage + 1) % _banners.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Container Utama Carousel Slider
        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _banners.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final item = _banners[index];
              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  return child!;
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: item['gradient'],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Dekorasi Pola Lingkaran Abstrak di Background Card (Elemen Estetik)
                      Positioned(
                        right: -30,
                        top: -30,
                        child: CircleAvatar(
                          radius: 70,
                          backgroundColor: Colors.white.withOpacity(0.04),
                        ),
                      ),
                      
                      // Konten Teks di dalam Card
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Tag Kategori Kecil di Atas
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item['tag'],
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Judul Utama Banner
                            Text(
                              item['title'],
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Deskripsi / Keterangan Singkat
                            Text(
                              item['desc'],
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        
        const SizedBox(height: 10),

        // Dot Indicators Minimalis di Bawah Carousel
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 6),
              height: 5,
              width: _currentPage == index ? 16 : 5,
              decoration: BoxDecoration(
                color: _currentPage == index ? _accent : _textMuted.withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}