import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../l10n/app_localizations.dart';
import '../providers/cashier_provider.dart';

class CashierSidebar extends ConsumerWidget {
  final VoidCallback? onInputMenuTap;
  final VoidCallback? onClose;
  final VoidCallback? onHomeTap;
  final VoidCallback? onRiwayatTap;
  final VoidCallback? onRekapitulasiTap;
  final VoidCallback? onNotifikasiTap;
  final VoidCallback? onInvoiceSettingsTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onPrinterTap;
  final VoidCallback? onProfilTap;
  final VoidCallback? onBukaShiftTap;
  final VoidCallback? onTutupShiftTap;
  final VoidCallback? onRiwayatShiftTap;
  final VoidCallback? onLogout;

  const CashierSidebar({
    super.key,
    this.onInputMenuTap,
    this.onClose,
    this.onHomeTap,
    this.onRiwayatTap,
    this.onRekapitulasiTap,
    this.onNotifikasiTap,
    this.onInvoiceSettingsTap,
    this.onSettingsTap,
    this.onPrinterTap,
    this.onProfilTap,
    this.onBukaShiftTap,
    this.onTutupShiftTap,
    this.onRiwayatShiftTap,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeShift = ref.watch(activeShiftProvider);
    final l10n = AppLocalizations.of(context);

    return Container(
      width: 280,
      color: const Color(0xFF2C1810),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4A04A).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.local_cafe_rounded,
                        color: Color(0xFFD4A04A), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Coffee POS',
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: onClose,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF3E2723), height: 1),
            const SizedBox(height: 12),
            _SidebarItem(
              icon: Icons.store_rounded,
              label: l10n.home,
              onTap: () {
                onClose?.call();
                onHomeTap?.call();
              },
            ),
            _SidebarItem(
              icon: Icons.menu_book_rounded,
              label: l10n.inputMenu,
              trailing: Icons.chevron_right,
              onTap: () {
                onClose?.call();
                onInputMenuTap?.call();
              },
            ),
            _SidebarItem(
              icon: Icons.history_rounded,
              label: l10n.history,
              onTap: () {
                onClose?.call();
                onRiwayatTap?.call();
              },
            ),
            _SidebarItem(
              icon: Icons.bar_chart_rounded,
              label: l10n.recap,
              onTap: () {
                onClose?.call();
                onRekapitulasiTap?.call();
              },
            ),
            _SidebarItem(
              icon: Icons.notifications_rounded,
              label: l10n.notifications,
              trailing: Icons.chevron_right,
              onTap: () {
                onClose?.call();
                onNotifikasiTap?.call();
              },
            ),
            _SidebarItem(
              icon: Icons.receipt_long_rounded,
              label: l10n.invoiceSettings,
              trailing: Icons.chevron_right,
              onTap: () {
                onClose?.call();
                onInvoiceSettingsTap?.call();
              },
            ),
            _SidebarItem(
              icon: Icons.print_rounded,
              label: l10n.printer,
              trailing: Icons.chevron_right,
              onTap: () {
                onClose?.call();
                onPrinterTap?.call();
              },
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Divider(color: Color(0xFF3E2723), height: 1),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 16, 4),
              child: Text(
                l10n.shift,
                style: GoogleFonts.dmSans(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            _SidebarItem(
              icon: Icons.lock_open_rounded,
              label: activeShift != null ? 'Shift Aktif' : l10n.openShift,
              onTap: () {
                onClose?.call();
                onBukaShiftTap?.call();
              },
            ),
            _SidebarItem(
              icon: Icons.lock_rounded,
              label: l10n.closeShift,
              disabled: activeShift == null,
              onTap: activeShift == null
                  ? null
                  : () {
                      onClose?.call();
                      onTutupShiftTap?.call();
                    },
            ),
            _SidebarItem(
              icon: Icons.event_note_rounded,
              label: l10n.shiftHistory,
              trailing: Icons.chevron_right,
              onTap: () {
                onClose?.call();
                onRiwayatShiftTap?.call();
              },
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Divider(color: Color(0xFF3E2723), height: 1),
            ),
            _SidebarItem(
              icon: Icons.settings_rounded,
              label: l10n.settings,
              trailing: Icons.chevron_right,
              onTap: () {
                onClose?.call();
                onSettingsTap?.call();
              },
            ),
            _SidebarItem(
              icon: Icons.person_rounded,
              label: l10n.profile,
              onTap: () {
                onClose?.call();
                onProfilTap?.call();
              },
            ),
            _SidebarItem(
              icon: Icons.logout_rounded,
              label: l10n.logout,
              onTap: () {
                onClose?.call();
                onLogout?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final IconData? trailing;
  final bool disabled;

  const _SidebarItem({
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = disabled || onTap == null;
    final opacity = isDisabled ? 0.35 : 1.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: GestureDetector(
        onTap: isDisabled ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Opacity(
                opacity: opacity,
                child: Icon(icon,
                    color: Colors.white.withValues(alpha: 0.7), size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Opacity(
                  opacity: opacity,
                  child: Text(
                    label,
                    style: GoogleFonts.dmSans(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              if (trailing != null)
                Opacity(
                  opacity: opacity,
                  child: Icon(trailing,
                      color: Colors.white.withValues(alpha: 0.4), size: 18),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
