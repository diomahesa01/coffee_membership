import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../providers/auth_provider.dart';
import '../../../routes/route_names.dart';
import 'cashier_home_screen.dart';
import 'cashier_history_screen.dart';
import 'cashier_profile_screen.dart';
import 'cashier_recap_screen.dart';
import 'cashier_menu_management_screen.dart';
import 'cashier_notification_settings_screen.dart';
import 'cashier_invoice_settings_screen.dart';
import 'cashier_printer_settings_screen.dart';
import 'cashier_settings_screen.dart';
import 'close_shift_screen.dart';
import 'open_shift_screen.dart';
import 'shift_history_screen.dart';
import '../widgets/cashier_sidebar.dart';
import '../providers/cashier_provider.dart';
import '../../../theme/app_theme.dart';

class CashierShellScreen extends ConsumerStatefulWidget {
  const CashierShellScreen({super.key});

  @override
  ConsumerState<CashierShellScreen> createState() => _CashierShellScreenState();
}

class _CashierShellScreenState extends ConsumerState<CashierShellScreen> {
  bool _roleChecked = false;
  bool _isSidebarOpen = false;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _verifyRole();
  }

  void _openSidebar() => setState(() => _isSidebarOpen = true);
  void _closeSidebar() => setState(() => _isSidebarOpen = false);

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
      ref.read(cashierPrinterProvider.notifier).tryReconnect();
      _checkActiveShift();
    }
  }

  Future<void> _checkActiveShift() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (uid.isEmpty) return;

    try {
      final shiftService = ref.read(cashierShiftServiceProvider);
      final shift = await shiftService.getActiveShift(uid);

      if (!mounted) return;

      if (shift != null) {
        ref.read(activeShiftProvider.notifier).setShift(shift);
      }
    } catch (e) {
      debugPrint('[SHIFT CHECK ERROR] ===== CHECK FAILED =====');
      debugPrint('[SHIFT CHECK ERROR] Message: $e');
    }
  }

  Future<void> _handleShiftClosed() async {
    ref.read(activeShiftProvider.notifier).clear();
    ref.read(cartProvider.notifier).clear();
    if (mounted) {
      setState(() => _currentPage = 0);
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
      backgroundColor: context.cashierBackground,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentPage,
            children: [
              CashierHomeScreen(onMenuTap: _openSidebar),
              CashierHistoryScreen(onBack: () => setState(() => _currentPage = 0)),
              CashierProfileScreen(
                onLogout: _logout,
                onBack: () => setState(() => _currentPage = 0),
              ),
              CashierRecapScreen(onBack: () => setState(() => _currentPage = 0)),
            ],
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: _isSidebarOpen ? 1.0 : 0.0,
            child: IgnorePointer(
              ignoring: !_isSidebarOpen,
              child: GestureDetector(
                onTap: _closeSidebar,
                child: Container(color: Colors.black.withValues(alpha: 0.5)),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
            left: _isSidebarOpen ? 0 : -280,
            top: 0,
            bottom: 0,
            child: SizedBox(
              width: 280,
              child: CashierSidebar(
                onClose: _closeSidebar,
                onHomeTap: () {
                  setState(() => _currentPage = 0);
                  _closeSidebar();
                },
                onRiwayatTap: () {
                  setState(() => _currentPage = 1);
                  _closeSidebar();
                },
                onRekapitulasiTap: () {
                  setState(() => _currentPage = 3);
                  _closeSidebar();
                },
                onNotifikasiTap: () {
                  _closeSidebar();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const CashierNotificationSettingsScreen()),
                  );
                },
                onInvoiceSettingsTap: () {
                  _closeSidebar();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const CashierInvoiceSettingsScreen()),
                  );
                },
                onSettingsTap: () {
                  _closeSidebar();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CashierSettingsScreen()),
                  );
                },
                onPrinterTap: () {
                  _closeSidebar();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CashierPrinterSettingsScreen()),
                  );
                },
                onProfilTap: () {
                  setState(() => _currentPage = 2);
                  _closeSidebar();
                },
                onInputMenuTap: () {
                  _closeSidebar();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CashierMenuManagementScreen()),
                  );
                },
                onBukaShiftTap: () {
                  _closeSidebar();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const OpenShiftScreen()),
                  );
                },
                onTutupShiftTap: () {
                  _closeSidebar();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CloseShiftScreen()),
                  ).then((closed) {
                    if (closed == true) {
                      _handleShiftClosed();
                    }
                  });
                },
                onRiwayatShiftTap: () {
                  _closeSidebar();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ShiftHistoryScreen()),
                  );
                },
                onLogout: _logout,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
