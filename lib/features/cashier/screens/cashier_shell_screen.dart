import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../providers/auth_provider.dart';
import '../../../routes/route_names.dart';
import 'cashier_home_screen.dart';
import 'cashier_history_screen.dart';
import 'cashier_profile_screen.dart';
import '../providers/cashier_provider.dart';

class CashierShellScreen extends ConsumerStatefulWidget {
  const CashierShellScreen({super.key});

  @override
  ConsumerState<CashierShellScreen> createState() => _CashierShellScreenState();
}

class _CashierShellScreenState extends ConsumerState<CashierShellScreen> {
  int _currentIndex = 0;
  bool _roleChecked = false;

  @override
  void initState() {
    super.initState();
    _verifyRole();
  }

  Future<void> _verifyRole() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      if (mounted) Navigator.pushReplacementNamed(context, RouteNames.login);
      return;
    }
    final role = await ref.read(authServiceProvider).dapatkanRoleUser(uid);
    if (!mounted) return;
    if (role != 'kasir') {
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, RouteNames.admin);
      } else {
        Navigator.pushReplacementNamed(context, RouteNames.home);
      }
    } else {
      setState(() => _roleChecked = true);
    }
  }

  Future<void> _logout() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Logout Kasir',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
        content: Text('Yakin ingin keluar?',
            style: GoogleFonts.dmSans()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal',
                style: GoogleFonts.dmSans(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Logout',
                style: GoogleFonts.dmSans(
                    color: Colors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await ref.read(cashierAuthProvider).logout();
      if (mounted) Navigator.pushReplacementNamed(context, RouteNames.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_roleChecked) {
      return const Scaffold(
        backgroundColor: Color(0xFF3E2723),
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const CashierHomeScreen(),
          const CashierHistoryScreen(),
          CashierProfileScreen(onLogout: _logout),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      (_currentIndex == 0, Icons.store_rounded, 'Home'),
      (_currentIndex == 1, Icons.history_rounded, 'Riwayat'),
      (_currentIndex == 2, Icons.person_rounded, 'Profil'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: items.map((item) {
              final isSelected = item.$1;
              final icon = item.$2;
              final label = item.$3;
              return GestureDetector(
                onTap: () {
                  setState(() => _currentIndex = items.indexOf(item));
                },
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF3E2723).withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon,
                          color: isSelected
                              ? const Color(0xFF3E2723)
                              : Colors.grey,
                          size: 22),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.normal,
                          color: isSelected
                              ? const Color(0xFF3E2723)
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
