import 'package:flutter/material.dart';
import '../../services/notification_service.dart'; // ✅ Import service notifikasi sesuai struktur foldermu
import 'home_screen.dart';
import 'qr_screen.dart';
import 'reward_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    QrScreen(),
    RewardScreen(),
    ProfileScreen(),
  ];

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.home_rounded, label: 'Home'), // Menggunakan ikon rounded agar lebih modern
    _NavItem(icon: Icons.qr_code_rounded, label: 'QR Card'),
    _NavItem(icon: Icons.card_giftcard_rounded, label: 'Reward'),
    _NavItem(icon: Icons.person_rounded, label: 'Profil'),
  ];

  @override
  void initState() {
    super.initState();
    // 🚀 Inisialisasi fitur notifikasi begitu halaman navigasi utama aktif
    _initNotification();
  }

  // Fungsi async untuk memicu fitur push notification
  Future<void> _initNotification() async {
    NotificationService notificationService = NotificationService();
    await notificationService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Hanya boleh keluar app kalau sedang di tab Home
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        setState(() => _currentIndex = 0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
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
            color: Colors.grey.withValues(alpha: 0.1), // Sedikit diperhalus bayangannya
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12), // Optimasi padding
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_navItems.length, (index) {
              final item = _navItems[index];
              final selected = index == _currentIndex;
              return _navButton(item, selected, () {
                setState(() => _currentIndex = index);
              });
            }),
          ),
        ),
      ),
    );
  }

  Widget _navButton(_NavItem item, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250), // Transisi animasi diperhalus sedikit
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), // Padding tombol dioptimasi agar bentuk pil seimbang
        decoration: BoxDecoration(
          color: selected ? Colors.brown.shade50 : Colors.transparent,
          borderRadius: BorderRadius.circular(20), // Membuat sudut pil lebih melengkung modern
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              color: selected ? Colors.brown : Colors.grey.shade500,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 11,
                color: selected ? Colors.brown : Colors.grey.shade600,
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

  const _NavItem({
    required this.icon,
    required this.label,
  });
}