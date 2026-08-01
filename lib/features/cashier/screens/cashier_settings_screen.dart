import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../models/cashier_settings.dart';
import '../providers/cashier_provider.dart';

class CashierSettingsScreen extends ConsumerWidget {
  const CashierSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(cashierSettingsProvider);
    final notifier = ref.read(cashierSettingsProvider.notifier);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: context.cashierBackground,
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          _buildHeader(context, l10n),
          _sectionLabel(context, l10n.displaySection),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SectionCard(
              icon: Icons.palette_outlined,
              title: l10n.themeApp,
              children: [
                _SelectionCard(
                  icon: Icons.light_mode_rounded,
                  label: l10n.lightMode,
                  subtitle: l10n.lightModeDesc,
                  selected: settings.theme == CashierThemeOption.light,
                  onTap: () => notifier.setTheme(CashierThemeOption.light),
                ),
                const SizedBox(height: 10),
                _SelectionCard(
                  icon: Icons.dark_mode_rounded,
                  label: l10n.darkMode,
                  subtitle: l10n.darkModeDesc,
                  selected: settings.theme == CashierThemeOption.dark,
                  onTap: () => notifier.setTheme(CashierThemeOption.dark),
                ),
              ],
            ),
          ),
          _sectionLabel(context, l10n.languageSection),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SectionCard(
              icon: Icons.language_rounded,
              title: l10n.language,
              children: [
                _SelectionCard(
                  icon: Icons.translate_rounded,
                  label: l10n.indonesia,
                  subtitle: 'Bahasa Indonesia',
                  selected: settings.locale == CashierLocaleOption.id,
                  onTap: () => notifier.setLocale(CashierLocaleOption.id),
                ),
                const SizedBox(height: 10),
                _SelectionCard(
                  icon: Icons.language_rounded,
                  label: l10n.english,
                  subtitle: 'English',
                  selected: settings.locale == CashierLocaleOption.en,
                  onTap: () => notifier.setLocale(CashierLocaleOption.en),
                ),
              ],
            ),
          ),
          _sectionLabel(context, l10n.menuSection),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SectionCard(
              icon: Icons.grid_view_rounded,
              title: l10n.menuView,
              children: [
                _SelectionCard(
                  icon: Icons.grid_view_rounded,
                  label: l10n.menuGrid,
                  subtitle: 'Grid',
                  selected: settings.menuView == CashierMenuView.grid,
                  onTap: () => notifier.setMenuView(CashierMenuView.grid),
                ),
                const SizedBox(height: 10),
                _SelectionCard(
                  icon: Icons.view_list_rounded,
                  label: l10n.menuList,
                  subtitle: 'List',
                  selected: settings.menuView == CashierMenuView.list,
                  onTap: () => notifier.setMenuView(CashierMenuView.list),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SectionCard(
              icon: Icons.straighten_rounded,
              title: l10n.cardSize,
              children: [
                Slider(
                  value: settings.menuSize.index.toDouble(),
                  min: 0,
                  max: 2,
                  divisions: 2,
                  activeColor: const Color(0xFFD4A04A),
                  inactiveColor: context.cashierDivider,
                  label: switch (settings.menuSize) {
                    CashierMenuSize.small => l10n.sizeSmall,
                    CashierMenuSize.medium => l10n.sizeMedium,
                    CashierMenuSize.large => l10n.sizeLarge,
                  },
                  onChanged: (value) =>
                      notifier.setMenuSize(CashierMenuSize.values[value.round()]),
                ),
                Row(
                  children: [
                    Text(l10n.sizeSmall,
                        style: GoogleFonts.dmSans(
                            fontSize: 12, color: context.cashierFaint)),
                    const Spacer(),
                    Text(
                      switch (settings.menuSize) {
                        CashierMenuSize.small => l10n.sizeSmall,
                        CashierMenuSize.medium => l10n.sizeMedium,
                        CashierMenuSize.large => l10n.sizeLarge,
                      },
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFD4A04A),
                      ),
                    ),
                    const Spacer(),
                    Text(l10n.sizeLarge,
                        style: GoogleFonts.dmSans(
                            fontSize: 12, color: context.cashierFaint)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SectionCard(
              icon: Icons.view_column_rounded,
              title: l10n.columnCount,
              subtitle: settings.menuView == CashierMenuView.list
                  ? l10n.gridOnlyNote
                  : null,
              children: [
                Row(
                  children: [
                    for (final columns in const [2, 3, 4]) ...[
                      Expanded(
                        child: _ColumnOption(
                          value: columns,
                          label: l10n.columnCountN(columns),
                          selected:
                              settings.menuColumns == columns && settings.menuView == CashierMenuView.grid,
                          enabled: settings.menuView == CashierMenuView.grid,
                          onTap: () => notifier.setMenuColumns(columns),
                        ),
                      ),
                      if (columns != 4) const SizedBox(width: 10),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          color: context.cashierFaint,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFD4A04A).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.settings_rounded,
                    color: Color(0xFFD4A04A), size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settings,
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.cashierAppSettings,
                    style: GoogleFonts.dmSans(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.children,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cashierCard,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: context.cashierText.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 20, color: context.cashierText),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.cashierText,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: context.cashierMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _SelectionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _SelectionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected
            ? const Color(0xFFD4A04A).withValues(alpha: 0.10)
            : context.cashierCardAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected
              ? const Color(0xFFD4A04A)
              : context.cashierDivider,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFD4A04A).withValues(alpha: 0.2)
                    : context.cashierText.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                color: selected
                    ? const Color(0xFFB8860B)
                    : context.cashierMuted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: context.cashierText,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: context.cashierMuted,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: selected
                  ? const Icon(Icons.check_circle_rounded,
                      key: ValueKey('checked'),
                      size: 22,
                      color: Color(0xFFB8860B))
                  : Icon(Icons.circle_outlined,
                      key: const ValueKey('unchecked'),
                      size: 22,
                      color: context.cashierFaint),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColumnOption extends StatelessWidget {
  final int value;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _ColumnOption({
    required this.value,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final opacity = enabled ? 1.0 : 0.4;
    return Opacity(
      opacity: opacity,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFFD4A04A).withValues(alpha: 0.12)
                : context.cashierCardAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? const Color(0xFFD4A04A)
                  : context.cashierDivider,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.grid_view_rounded,
                size: 20,
                color: selected
                    ? const Color(0xFFB8860B)
                    : context.cashierMuted,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: context.cashierText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
