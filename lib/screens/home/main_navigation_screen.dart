import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/main_nav_controller.dart';
import '../../providers/notification_provider.dart';
import 'home_screen.dart';
import 'qr_screen.dart';

import 'event_screen.dart';
import 'profile_screen.dart';

// Token Warna Premium
const Color _primaryDark = Color(0xFF04383F); // Teal Gelap
const Color _textMuted = Color(0xFF8E8E93); // iOS Muted Gray

class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  ConsumerState<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    HomeScreen(),
    const EventScreen(),
    QrScreen(),
    const SizedBox.shrink(),
    ProfileScreen(),
  ];

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.event_rounded, label: 'Event'),
    _NavItem(icon: Icons.qr_code_rounded, label: 'QR Card'),
    _NavItem(icon: Icons.local_cafe_rounded, label: 'Pesan'),
    _NavItem(icon: Icons.person_rounded, label: 'Profil'),
  ];

  @override
  void initState() {
    super.initState();
    MainNavController.register((index) {
      if (mounted) setState(() => _currentIndex = index);
    });
    _initNotification();
  }

  @override
  void dispose() {
    MainNavController.unregister();
    super.dispose();
  }

  Future<void> _initNotification() async {
    await ref.read(notificationServiceProvider).initialize();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        setState(() => _currentIndex = 0);
      },
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_navItems.length, (index) {
              final item = _navItems[index];
              final selected = index == _currentIndex;
              
              // ✅ 4. Passing index ke fungsi _navButton
              return _navButton(item, selected, index, () {
                if (index == 3) {
                  Navigator.pushNamed(context, '/transaksi');
                } else {
                  setState(() => _currentIndex = index);
                }
              });
            }),
          ),
        ),
      ),
    );
  }

  // ✅ 5. Update parameter _navButton untuk menerima index
  Widget _navButton(_NavItem item, bool selected, int index, VoidCallback onTap) {
    // Mengecek apakah ini adalah tombol tengah (QR Card di index 2)
    final isCenterQr = index == 2; 

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: isCenterQr
          // Tampilan Khusus untuk tombol QR Card (Tengah)
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _primaryDark, // Background warna tema utama
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _primaryDark.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    item.icon,
                    color: Colors.white, // Icon warna putih agar kontras
                    size: 28, // Icon diperbesar sedikit
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 9,
                    height: 1.1,
                    color: _primaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            )
          // Tampilan standar untuk 4 tombol lainnya
          : AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? _primaryDark.withOpacity(0.08) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.icon,
                    color: selected ? _primaryDark : _textMuted,
                    size: 22,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      height: 1.1,
                      color: selected ? _primaryDark : _textMuted,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem({required this.icon, required this.label});
}