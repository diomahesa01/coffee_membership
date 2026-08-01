import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/hold_order_model.dart';
import '../models/product_model.dart';
import '../models/cart_item.dart';
import '../services/hold_order_service.dart';
import '../providers/cashier_provider.dart';

class HoldOrderScreen extends ConsumerStatefulWidget {
  const HoldOrderScreen({super.key});

  @override
  ConsumerState<HoldOrderScreen> createState() => _HoldOrderScreenState();
}

class _HoldOrderScreenState extends ConsumerState<HoldOrderScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _resumeHold(HoldOrder hold) async {
    final activeOrder = ref.read(activeOrderProvider);
    if (activeOrder != null) {
      final action = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Text('Pesanan Belum Selesai',
              style: GoogleFonts.playfairDisplay(
                  fontWeight: FontWeight.w700)),
          content: Text(
            'Pesanan ${activeOrder.customerName} saat ini belum selesai.\n\n'
            'Simpan pesanan saat ini terlebih dahulu?',
            style: GoogleFonts.dmSans(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'cancel'),
              child: Text('Batal',
                  style: GoogleFonts.dmSans(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'hold_current'),
              child: Text('Hold Pesanan Saat Ini',
                  style: GoogleFonts.dmSans(
                      color: const Color(0xFF3E2723),
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

      if (action == null || action == 'cancel') return;

      if (action == 'hold_current') {
        await _holdCurrentOrder();
      }
    }

    if (!mounted) return;
    await _doResume(hold);
  }

  Future<void> _holdCurrentOrder() async {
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

  Future<void> _doResume(HoldOrder hold) async {
    final productService = ref.read(cashierProductProvider);
    final unavailableNames = <String>{};

    try {
      final snapshot = await productService.getProducts().first;
      final productMap = <String, CashierProduct>{};
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final product = CashierProduct.fromFirestore(data, doc.id);
        productMap[product.id] = product;
      }

      for (final item in hold.items) {
        final current = productMap[item.productId];
        if (current != null && !current.tersedia) {
          unavailableNames.add(item.nama);
        }
      }
    } catch (_) {}

    if (unavailableNames.isNotEmpty && mounted) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Text('Peringatan',
              style: GoogleFonts.playfairDisplay(
                  fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Beberapa menu dalam pesanan sudah tidak tersedia:',
                style: GoogleFonts.dmSans(fontSize: 13),
              ),
              const SizedBox(height: 12),
              ...unavailableNames.map((name) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            size: 16, color: Colors.orange[700]),
                        const SizedBox(width: 8),
                        Text('$name ',
                            style: GoogleFonts.dmSans(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                  )),
              const SizedBox(height: 12),
              Text(
                'Silakan periksa kembali pesanan sebelum melanjutkan pembayaran.',
                style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Batal',
                  style: GoogleFonts.dmSans(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Lanjutkan',
                  style: GoogleFonts.dmSans(
                      color: const Color(0xFF3E2723),
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

      if (proceed != true) return;
    }

    final cart = <CartItem>[];
    for (final item in hold.items) {
      final product = CashierProduct(
        id: item.productId,
        nama: item.nama,
        harga: item.harga,
        kategori: item.kategori,
      );
      for (int i = 0; i < item.quantity; i++) {
        final idx = cart.indexWhere((c) => c.product.id == product.id);
        if (idx >= 0) {
          cart[idx] = CartItem(
              product: cart[idx].product, quantity: cart[idx].quantity + 1);
        } else {
          cart.add(CartItem(product: product));
        }
      }
    }

    ref.read(cartProvider.notifier).clear();
    for (final c in cart) {
      for (int i = 0; i < c.quantity; i++) {
        ref.read(cartProvider.notifier).addItem(c.product);
      }
    }

    ref.read(activeOrderProvider.notifier).setOrder(
          hold.customerName,
          hold.tableNumber,
          orderType: hold.orderType,
        );

    final holdService = ref.read(holdOrderServiceProvider);
    holdService.deleteHoldOrder(hold.id);

    if (mounted) Navigator.pop(context);
  }

  Future<void> _confirmDelete(HoldOrder hold) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Pesanan',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
        content: Text(
          'Hapus pesanan ${hold.customerName} yang sedang di-hold?\n\n'
          'Pesanan yang dihapus tidak dapat dikembalikan.',
          style: GoogleFonts.dmSans(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                Text('Batal', style: GoogleFonts.dmSans(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus',
                style: GoogleFonts.dmSans(
                    color: Colors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final holdService = ref.read(holdOrderServiceProvider);
      await holdService.deleteHoldOrder(hold.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final holdService = ref.read(holdOrderServiceProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Pesanan Ditahan',
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700, fontSize: 18)),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _buildHoldList(holdService),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.dmSans(
            color: const Color(0xFF3E2723), fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Cari nama customer...',
          hintStyle:
              GoogleFonts.dmSans(color: Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded,
              color: Colors.grey[400], size: 22),
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  child: Icon(Icons.close_rounded,
                      color: Colors.grey[400], size: 20),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
      ),
    );
  }

  Widget _buildHoldList(HoldOrderService service) {
    return StreamBuilder<List<HoldOrder>>(
      stream: service.getHoldOrders(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                const SizedBox(height: 12),
                Text('Gagal memuat pesanan ditahan.',
                    style: GoogleFonts.dmSans(color: Colors.grey)),
              ],
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF3E2723)),
          );
        }

        var holds = snapshot.data!;
        if (_searchQuery.isNotEmpty) {
          holds = holds.where((h) {
            return h.customerName.toLowerCase().contains(_searchQuery) ||
                h.tableNumber.toLowerCase().contains(_searchQuery) ||
                h.id.toLowerCase().contains(_searchQuery);
          }).toList();
        }

        if (holds.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_rounded, size: 56, color: Colors.grey[300]),
                const SizedBox(height: 12),
                Text(
                  _searchQuery.isNotEmpty
                      ? 'Pesanan tidak ditemukan.'
                      : 'Belum ada pesanan ditahan.',
                  style: GoogleFonts.dmSans(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: holds.length,
          itemBuilder: (context, index) => _HoldCard(
            hold: holds[index],
            onResume: () => _resumeHold(holds[index]),
            onDelete: () => _confirmDelete(holds[index]),
          ),
        );
      },
    );
  }
}

class _HoldCard extends StatelessWidget {
  final HoldOrder hold;
  final VoidCallback onResume;
  final VoidCallback onDelete;

  const _HoldCard({
    required this.hold,
    required this.onResume,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final timeFmt = DateFormat('HH:mm');
    final currency = NumberFormat('#,###', 'id_ID');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_rounded,
                  size: 16, color: Colors.grey[400]),
              const SizedBox(width: 6),
              Text(hold.customerName,
                  style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: const Color(0xFF3E2723))),
              const SizedBox(width: 12),
              if (hold.orderType == 'takeaway') ...[
                Icon(Icons.shopping_bag_rounded,
                    size: 14, color: Colors.grey[400]),
                const SizedBox(width: 4),
                Text('Takeaway',
                    style: GoogleFonts.dmSans(
                        fontSize: 12, color: Colors.grey[500])),
              ] else ...[
                Icon(Icons.table_restaurant_rounded,
                    size: 14, color: Colors.grey[400]),
                const SizedBox(width: 4),
                Text('Meja ${hold.tableNumber}',
                    style: GoogleFonts.dmSans(
                        fontSize: 12, color: Colors.grey[500])),
              ],
              const Spacer(),
              Text(timeFmt.format(hold.heldAt),
                  style: GoogleFonts.dmSans(
                      fontSize: 11, color: Colors.grey[400])),
            ],
          ),
          const SizedBox(height: 8),
          ...hold.items.take(3).map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '${item.nama} x${item.quantity}',
                  style: GoogleFonts.dmSans(
                      fontSize: 12, color: Colors.grey[600]),
                ),
              )),
          if (hold.items.length > 3)
            Text('+${hold.items.length - 3} item lainnya',
                style: GoogleFonts.dmSans(
                    fontSize: 11, color: Colors.grey[400])),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('${hold.itemCount} item',
                  style: GoogleFonts.dmSans(
                      fontSize: 11, color: Colors.grey[400])),
              const SizedBox(width: 12),
              Text('Rp ${currency.format(hold.subtotal)}',
                  style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF3E2723))),
              const Spacer(),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Hapus',
                      style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: Colors.red[400],
                          fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onResume,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E2723),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Lanjutkan',
                      style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
