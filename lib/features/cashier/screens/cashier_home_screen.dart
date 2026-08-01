import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../models/product_model.dart';
import '../models/cashier_settings.dart';
import '../models/shift_model.dart';
import '../providers/cashier_provider.dart';
import 'cashier_payment_screen.dart';
import 'cashier_table_screen.dart';
import 'hold_order_screen.dart';
import 'open_shift_screen.dart';
import 'close_shift_screen.dart';
import '../models/hold_order_model.dart';

class CashierHomeScreen extends ConsumerStatefulWidget {
  final VoidCallback? onMenuTap;

  const CashierHomeScreen({super.key, this.onMenuTap});

  @override
  ConsumerState<CashierHomeScreen> createState() => _CashierHomeScreenState();
}

class _CashierHomeScreenState extends ConsumerState<CashierHomeScreen> {
  final _searchController = TextEditingController();
  Timer? _durationTimer;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _startDurationTimer();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _durationTimer?.cancel();
    super.dispose();
  }

  void _startDurationTimer() {
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _onSearchChanged() {
    ref.read(cashierSearchProvider.notifier).state = _searchController.text.trim().toLowerCase();
  }

  bool _checkShiftAndShowDialog(BuildContext context) {
    final activeShift = ref.read(activeShiftProvider);
    if (activeShift == null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Shift Belum Dibuka',
              style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
          content: Text('Silakan buka Shift terlebih dahulu.',
              style: GoogleFonts.dmSans()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Batal',
                  style: GoogleFonts.dmSans(color: Colors.grey)),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OpenShiftScreen()),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF3E2723),
              ),
              child: Text('Buka Shift',
                  style: GoogleFonts.dmSans(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _holdOrder(BuildContext context) async {
    if (!_checkShiftAndShowDialog(context)) return;
    
    final activeOrder = ref.read(activeOrderProvider);
    final cart = ref.read(cartProvider);
    if (activeOrder == null || cart.isEmpty) return;

    final holdService = ref.read(holdOrderServiceProvider);
    final now = DateTime.now();
    final id = 'HOLD-${now.millisecondsSinceEpoch}';

    final hold = HoldOrder(
      id: id,
      customerName: activeOrder.customerName,
      tableNumber: activeOrder.tableNumber,
      orderType: activeOrder.orderType,
      items: cart
          .map((item) => HoldCartItem(
                productId: item.product.id,
                nama: item.product.nama,
                harga: item.product.harga,
                quantity: item.quantity,
                subtotal: item.subtotal,
                kategori: item.product.kategori,
              ))
          .toList(),
      subtotal: ref.read(cartTotalProvider),
      createdAt: now,
      heldAt: now,
    );

    await holdService.saveHoldOrder(hold);
    ref.read(cartProvider.notifier).clear();
    ref.read(activeOrderProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final activeShift = ref.watch(activeShiftProvider);

    return Column(
      children: [
        _buildHeader(),
        _buildShiftStatusCard(activeShift),
        _buildCategoryFilter(),
        Expanded(child: _buildProductSection()),
        _buildCartSection(),
      ],
    );
  }

  Widget _buildShiftStatusCard(CashierShift? activeShift) {

    if (activeShift == null) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.circle, color: Colors.red[600], size: 14),
                const SizedBox(width: 8),
                Text(
                  'SHIFT BELUM DIBUKA',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.red[700],
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Silakan buka Shift untuk mulai menerima pesanan.',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: Colors.red[600],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OpenShiftScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                    ),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3E2723).withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_open_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Buka Shift',
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Active shift - show info with real-time duration
    final now = DateTime.now();
    final duration = now.difference(activeShift.startTime);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    String durationText;
    if (hours > 0) {
      durationText = '${hours}j ${minutes}m ${seconds}s';
    } else {
      durationText = '${minutes}m ${seconds}s';
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, color: Colors.green[600], size: 14),
              const SizedBox(width: 8),
              Text(
                'SHIFT AKTIF',
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.green[700],
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Text(
                durationText,
                style: GoogleFonts.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.green[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _shiftInfoRow('Nama Kasir', activeShift.cashierName, Icons.person_rounded),
          const SizedBox(height: 8),
          _shiftInfoRow('Jam Mulai', DateFormat('HH:mm', 'id').format(activeShift.startTime), Icons.access_time_rounded),
          const SizedBox(height: 8),
          _shiftInfoRow('Modal Awal', Formatters.currency(activeShift.openingBalance), Icons.monetization_on_rounded),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CloseShiftScreen()),
                ).then((closed) {
                  if (closed == true) {
                    // Shift closed, will be reflected via provider
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: Colors.green[300]!),
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_rounded, color: Colors.green[700], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Tutup Shift',
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w700,
                          color: Colors.green[700],
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shiftInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFF3E2723).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF3E2723), size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.dmSans(
                      fontSize: 10, color: Colors.grey[500])),
              const SizedBox(height: 2),
              Text(value,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF3E2723),
                  )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: widget.onMenuTap,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.menu_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Coffee POS',
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CashierTableScreen()),
                  );
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.table_restaurant_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const HoldOrderScreen()),
                  );
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.pause_circle_outline_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.dmSans(
                  color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Cari menu...',
                hintStyle: GoogleFonts.dmSans(
                    color: Colors.white.withValues(alpha: 0.4), fontSize: 14),
                prefixIcon: Icon(Icons.search_rounded,
                    color: Colors.white.withValues(alpha: 0.5), size: 22),
                suffixIcon: _searchController.text.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          _searchController.clear();
                        },
                        child: Icon(Icons.close_rounded,
                            color: Colors.white.withValues(alpha: 0.5),
                            size: 20),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    final selected = ref.watch(selectedCategoryProvider);
    final productService = ref.read(cashierProductProvider);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: StreamBuilder<QuerySnapshot>(
        stream: productService.getCategories(),
        builder: (context, snapshot) {
          final categories = <String>[];
          if (snapshot.hasData) {
            for (final doc in snapshot.data!.docs) {
              final data = doc.data() as Map<String, dynamic>;
              categories.add(data['name'] as String);
            }
          }
          final l10n = AppLocalizations.of(context);

          return Container(
            decoration: BoxDecoration(
              color: context.cashierCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.cashierDivider),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: PopupMenuButton<String>(
              onSelected: (value) {
                ref.read(selectedCategoryProvider.notifier).state =
                    value == l10n.allCategories ? null : value;
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              offset: const Offset(0, 8),
              itemBuilder: (context) {
                final items = <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: l10n.allCategories,
                    child: Row(
                      children: [
                        Icon(
                          Icons.check,
                          size: 16,
                          color: selected == null
                              ? const Color(0xFF3E2723)
                              : Colors.transparent,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.allCategories,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ];
                for (final cat in categories) {
                  items.add(
                    PopupMenuItem<String>(
                      value: cat,
                      child: Row(
                        children: [
                          Icon(
                            Icons.check,
                            size: 16,
                            color: selected == cat
                                ? const Color(0xFF3E2723)
                                : Colors.transparent,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            cat,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return items;
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(Icons.category_rounded,
                        color: context.cashierMuted,
                        size: 20),
                    const SizedBox(width: 10),
                    Text(
                      selected ?? l10n.allCategories,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: context.cashierText,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.keyboard_arrow_down_rounded,
                        color: context.cashierFaint, size: 22),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductSection() {
    final productService = ref.read(cashierProductProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final searchQuery = ref.watch(cashierSearchProvider);
    final settings = ref.watch(cashierSettingsProvider);

    final stream = selectedCategory == null
        ? productService.getProducts()
        : productService.getProductsByCategory(selectedCategory);

    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF3E2723)),
          );
        }

        var products = snapshot.data!.docs
            .map((doc) => CashierProduct.fromFirestore(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList();

        if (searchQuery.isNotEmpty) {
          products = products
              .where((p) => p.nama.toLowerCase().contains(searchQuery))
              .toList();
        }

        if (products.isEmpty) {
          final l10n = AppLocalizations.of(context);
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(searchQuery.isNotEmpty
                    ? Icons.search_off_rounded
                    : Icons.coffee_outlined,
                    size: 56, color: context.cashierFaint),
                const SizedBox(height: 12),
                Text(
                  searchQuery.isNotEmpty
                      ? l10n.menuNotFound
                      : l10n.noMenuYet,
                  style: GoogleFonts.dmSans(
                      color: context.cashierMuted, fontSize: 14),
                ),
                if (searchQuery.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.tryAnotherKeyword,
                      style: GoogleFonts.dmSans(
                          color: context.cashierFaint, fontSize: 12),
                    ),
                  ),
              ],
            ),
          );
        }

        final grid = GridView.builder(
          key: ValueKey('grid-${settings.menuColumns}-${settings.menuSize.name}'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: settings.menuColumns,
            childAspectRatio: settings.gridAspectRatio,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return _ProductCard(
              product: product,
              onTap: () {
                if (!_checkShiftAndShowDialog(context)) return;
                final added = ref.read(cartProvider.notifier).addItem(product);
                if (!added && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context)
                            .productUnavailable(product.nama),
                        style: GoogleFonts.dmSans(),
                      ),
                      backgroundColor: Colors.orange[800],
                    ),
                  );
                }
              },
            );
          },
        );

        final list = ListView.builder(
          key: const ValueKey('list'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ProductListTile(
                product: product,
                height: settings.listTileHeight,
                onTap: () {
                  if (!_checkShiftAndShowDialog(context)) return;
                  final added = ref.read(cartProvider.notifier).addItem(product);
                  if (!added && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context)
                              .productUnavailable(product.nama),
                          style: GoogleFonts.dmSans(),
                        ),
                        backgroundColor: Colors.orange[800],
                      ),
                    );
                  }
                },
              ),
            );
          },
        );

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          child: settings.menuView == CashierMenuView.grid ? grid : list,
        );
      },
    );
  }

  Widget _buildActiveOrderBanner() {
    final activeOrder = ref.watch(activeOrderProvider);
    if (activeOrder == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF3E2723).withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.person_rounded,
                size: 16, color: context.cashierMuted),
            const SizedBox(width: 6),
            Text(
              activeOrder.customerName,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: context.cashierText,
              ),
            ),
            Container(
              width: 4, height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: context.cashierFaint,
                shape: BoxShape.circle,
              ),
            ),
            if (activeOrder.orderType == 'takeaway') ...[
              Icon(Icons.shopping_bag_rounded,
                  size: 14, color: context.cashierMuted),
              const SizedBox(width: 4),
              Text(
                l10n.takeaway,
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.cashierText,
                ),
              ),
            ] else ...[
              Icon(Icons.table_restaurant_rounded,
                  size: 14, color: context.cashierMuted),
              const SizedBox(width: 4),
              Text(
                l10n.table(activeOrder.tableNumber),
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.cashierText,
                ),
              ),
            ],
            const Spacer(),
            GestureDetector(
              onTap: () => ref.read(activeOrderProvider.notifier).clear(),
              child: Icon(Icons.close_rounded,
                  size: 16, color: context.cashierFaint),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartSection() {
    final cart = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final count = ref.watch(cartItemCountProvider);
    final l10n = AppLocalizations.of(context);

    if (cart.isEmpty) {
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: context.cashierCard,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 12,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildActiveOrderBanner(),
              Row(
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      color: context.cashierFaint, size: 22),
                  const SizedBox(width: 10),
                  Text(l10n.noOrdersYet,
                      style: GoogleFonts.dmSans(
                          color: context.cashierMuted, fontSize: 13)),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: context.cashierText.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(l10n.payment,
                        style: GoogleFonts.dmSans(
                            color: context.cashierMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: context.cashierCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildActiveOrderBanner(),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.22,
              ),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                itemCount: cart.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = cart[index];
                  return _CartItemTile(
                    item: item,
                    onIncrement: () => ref.read(cartProvider.notifier)
                        .updateQuantity(item.product.id, item.quantity + 1),
                    onDecrement: () => ref.read(cartProvider.notifier)
                        .updateQuantity(item.product.id, item.quantity - 1),
                    onRemove: () => ref.read(cartProvider.notifier)
                        .removeItem(item.product.id),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.itemCount(count),
                          style: GoogleFonts.dmSans(
                              fontSize: 11, color: context.cashierMuted)),
                      Text(Formatters.currency(total),
                          style: GoogleFonts.playfairDisplay(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: context.cashierText)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => _holdOrder(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                      decoration: BoxDecoration(
                        color: context.cashierText.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.pause_rounded,
                              size: 16, color: context.cashierText),
                          const SizedBox(width: 4),
                          Text(l10n.hold,
                              style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w600,
                                  color: context.cashierText,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      if (!_checkShiftAndShowDialog(context)) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CashierPaymentScreen()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 13),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                        ),
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF3E2723).withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.pay,
                              style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  fontSize: 15)),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final CashierProduct product;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isAvailable = product.tersedia;
    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: context.cashierCard,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.cashierText
                          .withValues(alpha: isAvailable ? 0.05 : 0.02),
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: context.cashierCardAlt,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Icon(
                              _categoryIcon(product.kategori),
                              color: isAvailable
                                  ? context.cashierText
                                  : context.cashierFaint,
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isAvailable
                                  ? context.cashierText.withValues(alpha: 0.08)
                                  : context.cashierFaint.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              product.kategori,
                              style: GoogleFonts.dmSans(
                                fontSize: 8,
                                color: isAvailable
                                    ? context.cashierText
                                    : context.cashierMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isAvailable
                              ? context.cashierText
                              : context.cashierFaint,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              Formatters.currency(product.harga),
                              style: GoogleFonts.dmSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isAvailable
                                    ? const Color(0xFFD4A04A)
                                    : context.cashierFaint,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isAvailable)
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFF3E2723),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.add, size: 16, color: Colors.white),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!isAvailable)
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.orange[700]!.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppLocalizations.of(context).unavailable,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'kopi':
        return Icons.coffee_rounded;
      case 'non-kopi':
        return Icons.local_drink_rounded;
      case 'makanan':
        return Icons.restaurant_rounded;
      case 'pastry':
        return Icons.cake_rounded;
      default:
        return Icons.coffee_rounded;
    }
  }
}

class _ProductListTile extends StatelessWidget {
  final CashierProduct product;
  final double height;
  final VoidCallback onTap;

  const _ProductListTile({
    required this.product,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = product.tersedia;
    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: context.cashierCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.cashierDivider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: context.cashierText.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _categoryIcon(product.kategori),
                color: isAvailable
                    ? const Color(0xFFD4A04A)
                    : context.cashierFaint,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isAvailable
                          ? context.cashierText
                          : context.cashierFaint,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        Formatters.currency(product.harga),
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isAvailable
                              ? const Color(0xFFD4A04A)
                              : context.cashierFaint,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: context.cashierText.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.kategori,
                          style: GoogleFonts.dmSans(
                            fontSize: 9,
                            color: context.cashierMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (isAvailable)
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFF3E2723),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add, size: 18, color: Colors.white),
              )
            else
              Icon(Icons.block_rounded, size: 20, color: context.cashierFaint),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'kopi':
        return Icons.coffee_rounded;
      case 'non-kopi':
        return Icons.local_drink_rounded;
      case 'makanan':
        return Icons.restaurant_rounded;
      case 'pastry':
        return Icons.cake_rounded;
      default:
        return Icons.coffee_rounded;
    }
  }
}

class _CartItemTile extends StatelessWidget {
  final dynamic item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const _CartItemTile({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.nama,
                    style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: context.cashierText)),
                const SizedBox(height: 2),
                Text(Formatters.currency(item.product.harga),
                    style: GoogleFonts.dmSans(
                        fontSize: 11, color: context.cashierMuted)),
              ],
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: onDecrement,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E2723).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.remove, size: 16,
                      color: Color(0xFF3E2723)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('${item.quantity}',
                    style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: context.cashierText)),
              ),
              GestureDetector(
                onTap: onIncrement,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E2723),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add, size: 16,
                      color: Colors.white),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.delete_outline, size: 16,
                      color: Colors.red[400]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
