import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/formatters.dart';
import '../models/product_model.dart';
import '../providers/cashier_provider.dart';
import 'cashier_payment_screen.dart';

class CashierOrdersScreen extends ConsumerWidget {
  const CashierOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productService = ref.read(cashierProductProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final cart = ref.watch(cartProvider);
    final cartTotal = ref.watch(cartTotalProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    return Container(
      color: const Color(0xFFFDF6EE),
      child: Column(
        children: [
          _buildHeader(),
          _buildCategoryFilter(ref, productService, selectedCategory),
          Expanded(
            child: _buildProductGrid(ref, productService, selectedCategory),
          ),
          if (cartCount > 0) _buildCartBar(context, ref, cart, cartTotal, cartCount),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 16),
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
          Text(
            'Pesanan Baru',
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pilih produk untuk ditambahkan',
            style: GoogleFonts.dmSans(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter(WidgetRef ref, productService, String? selectedCategory) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: StreamBuilder<dynamic>(
        stream: productService.getCategories(),
        builder: (context, snapshot) {
          final categories = <String>[];
          if (snapshot.hasData) {
            for (final doc in snapshot.data!.docs) {
              categories.add(doc['name'] as String);
            }
          }

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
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
                    value == 'Semua Kategori' ? null : value;
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              offset: const Offset(0, 8),
              itemBuilder: (context) {
                final items = <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'Semua Kategori',
                    child: Row(
                      children: [
                        Icon(
                          Icons.check,
                          size: 16,
                          color: selectedCategory == null
                              ? const Color(0xFF3E2723)
                              : Colors.transparent,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Semua Kategori',
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF3E2723),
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
                            color: selectedCategory == cat
                                ? const Color(0xFF3E2723)
                                : Colors.transparent,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            cat,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF3E2723),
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
                        color: const Color(0xFF3E2723).withValues(alpha: 0.5),
                        size: 20),
                    const SizedBox(width: 10),
                    Text(
                      selectedCategory ?? 'Semua Kategori',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF3E2723),
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.keyboard_arrow_down_rounded,
                        color: Colors.grey[500], size: 22),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductGrid(WidgetRef ref, productService, String? selectedCategory) {
    final stream = selectedCategory == null
        ? productService.getProducts()
        : productService.getProductsByCategory(selectedCategory);

    return StreamBuilder<dynamic>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.coffee_outlined, size: 48, color: Colors.grey[300]),
                const SizedBox(height: 12),
                Text('Belum ada produk',
                    style: GoogleFonts.dmSans(color: Colors.grey)),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.75,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final product = CashierProduct.fromFirestore(data, doc.id);

            return _ProductCard(
              product: product,
              onTap: () {
                final added = ref.read(cartProvider.notifier).addItem(product);
                if (!added && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.nama} sedang tidak tersedia.',
                          style: GoogleFonts.dmSans()),
                      backgroundColor: Colors.orange[800],
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }

  Widget _buildCartBar(BuildContext context, WidgetRef ref, List<dynamic> cart, int total, int count) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x15000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _showCartSheet(context, ref),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF3E2723).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    const Icon(Icons.shopping_cart_outlined,
                        color: Color(0xFF3E2723), size: 24),
                    if (count > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: Color(0xFFD4A04A),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text('$count',
                                style: GoogleFonts.dmSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$count item',
                      style: GoogleFonts.dmSans(
                          fontSize: 12, color: Colors.grey)),
                  Text(Formatters.currency(total),
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF3E2723))),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _showCartSheet(context, ref),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF3E2723),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text('Lihat',
                    style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCartSheet(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider);
    final total = ref.read(cartTotalProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Keranjang',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF3E2723))),
                  TextButton(
                    onPressed: () {
                      ref.read(cartProvider.notifier).clear();
                      Navigator.pop(context);
                    },
                    child: Text('Hapus Semua',
                        style: GoogleFonts.dmSans(
                            color: Colors.red, fontSize: 13)),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: cart.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_cart_outlined,
                              size: 48, color: Colors.grey[300]),
                          const SizedBox(height: 8),
                          Text('Keranjang kosong',
                              style: GoogleFonts.dmSans(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: cart.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = cart[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.product.nama,
                                        style: GoogleFonts.dmSans(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color: const Color(0xFF3E2723))),
                                    const SizedBox(height: 2),
                                    Text(Formatters.currency(item.product.harga),
                                        style: GoogleFonts.dmSans(
                                            fontSize: 12,
                                            color: Colors.grey)),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => ref.read(cartProvider.notifier)
                                        .updateQuantity(item.product.id, item.quantity - 1),
                                    child: Container(
                                      width: 32, height: 32,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF3E2723).withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.remove, size: 18,
                                          color: Color(0xFF3E2723)),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Text('${item.quantity}',
                                        style: GoogleFonts.dmSans(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                            color: const Color(0xFF3E2723))),
                                  ),
                                  GestureDetector(
                                    onTap: () => ref.read(cartProvider.notifier)
                                        .updateQuantity(item.product.id, item.quantity + 1),
                                    child: Container(
                                      width: 32, height: 32,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF3E2723),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.add, size: 18,
                                          color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total',
                            style: GoogleFonts.dmSans(
                                fontSize: 12, color: Colors.grey)),
                        Text(Formatters.currency(total),
                            style: GoogleFonts.playfairDisplay(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF3E2723))),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CashierPaymentScreen(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3E2723),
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
                          Text('Bayar',
                              style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                          const SizedBox(width: 8),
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

  const _ProductCard({
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = product.tersedia;
    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723).withValues(alpha: isAvailable ? 0.06 : 0.02),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.coffee_rounded,
                  color: isAvailable ? const Color(0xFF3E2723) : Colors.grey[400],
                  size: 24),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                product.nama,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isAvailable ? const Color(0xFF3E2723) : Colors.grey[400],
                ),
              ),
            ),
            const SizedBox(height: 4),
            if (isAvailable)
              Text(
                Formatters.currency(product.harga),
                style: GoogleFonts.dmSans(
                  fontSize: 10,
                  color: const Color(0xFFD4A04A),
                  fontWeight: FontWeight.w600,
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.orange[700]!.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Tidak Tersedia',
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
