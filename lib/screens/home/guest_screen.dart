import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── IMPORT SUB-PAGES ───────────────────────────────────────────────────────
import 'widget_home_tamu.dart';
import 'widget_info_kedai_tamu.dart';
import 'widget_menu_tamu.dart';
import 'widget_rewards_tamu.dart';
import 'widget_profil_tamu.dart';

class GuestScreen extends ConsumerStatefulWidget {
  const GuestScreen({super.key});

  // Konstanta warna tema global agar bisa diakses oleh sub-halaman
  static const kGreen   = Color(0xFF1B3827);
  static const kCaramel = Color(0xFFC8854A);
  static const kCream   = Color(0xFFF5F0E6);
  static const kPaper   = Color(0xFFFFFFFF);
  static const kInk     = Color(0xFF1A0A00);

  // Fungsi global untuk memicu Bottom Sheet Login
  static void tampilkanLoginSheet(BuildContext context, {String? pesanKhusus}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LockedFeatureSheet(
        pesan: pesanKhusus ??
            'Login untuk mengakses fitur ini dan nikmati semua keuntungan membership',
      ),
    );
  }

  @override
  ConsumerState<GuestScreen> createState() => _GuestScreenState();
}

class _GuestScreenState extends ConsumerState<GuestScreen> {
  int _currentIndex = 0;
  late List<Widget> _halaman;

  @override
  void initState() {
    super.initState();
    _halaman = [
      const WidgetHomeTamu(),       // Index 0
      const WidgetInfoKedaiTamu(),  // Index 1
      const WidgetMenuTamu(),       // Index 2
      const WidgetRewardsTamu(),    // Index 3
      const WidgetProfilTamu(),     // Index 4
    ];
  }

  void _onTabTapped(int index) {
    // PERBAIKAN: Seluruh halaman sekarang bisa diakses oleh Tamu secara mulus.
    // Fitur sensitif/terkunci akan dihadang langsung di dalam sub-halamannya masing-masing.
    setState(() { _currentIndex = index; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GuestScreen.kGreen,
      body: IndexedStack(
        index: _currentIndex,
        children: _halaman,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 15, offset: const Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(0, Icons.home_rounded, 'Beranda'),
                _buildNavItem(1, Icons.storefront_rounded, 'Kedai'),
                _buildHighlightedMenuButton(),
                _buildNavItem(3, Icons.stars_rounded, 'Rewards'),
                _buildNavItem(4, Icons.person_rounded, 'Profil'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => _onTabTapped(index),
        splashColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? GuestScreen.kGreen : Colors.grey.shade400, size: 24),
            const SizedBox(height: 4),
            Text(label, style: GoogleFonts.dmSans(fontSize: 10, color: isSelected ? GuestScreen.kGreen : Colors.grey.shade400)),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlightedMenuButton() {
    return Expanded(
      child: GestureDetector(
        onTap: () => _onTabTapped(2),
        child: Container(
          transform: Matrix4.translationValues(0.0, -10.0, 0.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: GuestScreen.kGreen, shape: BoxShape.circle, boxShadow: [BoxShadow(color: GuestScreen.kGreen.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))]),
                child: const Icon(Icons.restaurant_menu_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(height: 4),
              Text('Menu', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.bold, color: GuestScreen.kGreen)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── BOTTOM SHEET LOGIN TERKUNCI ─────────────────────────────────────────────
class _LockedFeatureSheet extends StatelessWidget {
  final String pesan;
  const _LockedFeatureSheet({required this.pesan});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(50))),
          const SizedBox(height: 24),
          const Icon(Icons.lock_rounded, color: GuestScreen.kGreen, size: 48),
          const SizedBox(height: 16),
          Text('Fitur Member Only', style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700, color: GuestScreen.kInk)),
          const SizedBox(height: 10),
          Text(pesan, style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 14), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/register');
              },
              style: ElevatedButton.styleFrom(backgroundColor: GuestScreen.kGreen, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50))),
              child: const Text('Daftar Sekarang', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}