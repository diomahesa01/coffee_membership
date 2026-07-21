import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/app_router.dart';

// ─── Token Warna Premium Minimalist White ───────────────────────────────────
const Color _bgLight     = Color(0xFFFFFFFF); 
const Color _primaryDark = Color(0xFF04383F); 
const Color _accent      = Color(0xFFC9967A); 
const Color _textMuted   = Color(0xFF8E8E93); 

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {

  @override
  void initState() {
    super.initState();
    _inisialisasiAplikasi();
  }

  Future<void> _inisialisasiAplikasi() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final route = await AppRouter.getInitialRoute();
    if (mounted) {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: Stack(
        children: [
          // Konten Utama di Tengah (Kata kunci 'const' dihapus dari Stack agar dinamis)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Ikon Logo Kopi Minimalis Mewah
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: _bgLight,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.coffee_rounded,
                    color: _primaryDark,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 24),
                // Nama Utama Aplikasi
                Text(
                  'THINK COFFEE',
                  style: GoogleFonts.montserrat(
                    color: _primaryDark,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 6),
                // Tagline Minimalis
                Text(
                  'Premium Membership Experience',
                  style: GoogleFonts.poppins(
                    color: _textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          // Loading Indicator di Bagian Bawah (iOS Style)
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: Column(
                children: [
                  const CupertinoActivityIndicator(
                    color: _accent,
                    radius: 12,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Securing your connection...',
                    style: GoogleFonts.poppins(
                      color: _textMuted,
                      fontSize: 11,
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