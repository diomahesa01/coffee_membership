import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../utils/formatters.dart';
import '../models/payment_model.dart';
import '../models/product_model.dart';
import '../providers/cashier_provider.dart';

class CashierPaymentScreen extends ConsumerStatefulWidget {
  const CashierPaymentScreen({super.key});

  @override
  ConsumerState<CashierPaymentScreen> createState() =>
      _CashierPaymentScreenState();
}

class _CashierPaymentScreenState extends ConsumerState<CashierPaymentScreen> {
  PaymentMethod _selectedPayment = PaymentMethod.cash;
  final _notesController = TextEditingController();
  final _cashAmountController = TextEditingController();
  bool _isProcessing = false;
  int _amountReceived = 0;

  final _quickNominals = [20000, 50000, 100000, 200000, 500000];

  final _paymentMethods = [
    (PaymentMethod.cash, 'Tunai', Icons.money_rounded),
    (PaymentMethod.qris, 'QRIS', Icons.qr_code_scanner_rounded),
    (PaymentMethod.debit, 'Debit', Icons.credit_card_rounded),
    (PaymentMethod.eWallet, 'E-Wallet', Icons.wallet_rounded),
  ];

  @override
  void dispose() {
    _notesController.dispose();
    _cashAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final subtotal = ref.watch(cartTotalProvider);
    final activeOrder = ref.watch(activeOrderProvider);

    if (cart.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
      return const SizedBox.shrink();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Pembayaran',
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700, fontSize: 18)),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderSummary(cart, subtotal, activeOrder),
            const SizedBox(height: 20),
            _buildPaymentMethods(),
            if (_selectedPayment == PaymentMethod.cash) ...[
              const SizedBox(height: 20),
              _buildCashForm(subtotal),
            ],
            const SizedBox(height: 20),
            _buildNotesField(),
            const SizedBox(height: 24),
            Center(
              child: _buildPayButton(subtotal),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(List<dynamic> cart, int subtotal, ActiveOrder? activeOrder) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
          Text('Ringkasan Pesanan',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3E2723))),
          const SizedBox(height: 12),
          const _OrderIdPreview(),
          if (activeOrder != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.person_rounded, size: 18,
                      color: const Color(0xFF3E2723).withValues(alpha: 0.6)),
                  const SizedBox(width: 8),
                  Text(
                    activeOrder.customerName,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF3E2723),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (activeOrder.orderType == 'takeaway') ...[
                    Icon(Icons.shopping_bag_rounded, size: 16,
                        color: const Color(0xFF3E2723).withValues(alpha: 0.6)),
                    const SizedBox(width: 4),
                    Text(
                      'Takeaway',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF3E2723),
                      ),
                    ),
                  ] else ...[
                    Icon(Icons.table_restaurant_rounded, size: 16,
                        color: const Color(0xFF3E2723).withValues(alpha: 0.6)),
                    const SizedBox(width: 6),
                    Text(
                      'Meja ${activeOrder.tableNumber}',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF3E2723),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          ...cart.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                          '${item.product.nama} x${item.quantity}',
                          style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: const Color(0xFF3E2723))),
                    ),
                    Text(Formatters.currency(item.subtotal),
                        style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF3E2723))),
                  ],
                ),
              )),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal',
                  style: GoogleFonts.dmSans(
                      fontSize: 14, color: Colors.grey)),
              Text(Formatters.currency(subtotal),
                  style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF3E2723))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total',
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF3E2723))),
              Text(Formatters.currency(subtotal),
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFD4A04A))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
          Text('Metode Pembayaran',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3E2723))),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _paymentMethods.map((m) {
              final isSelected = _selectedPayment == m.$1;
              return GestureDetector(
                onTap: () => setState(() => _selectedPayment = m.$1),
                child: Container(
                  width: (MediaQuery.of(context).size.width - 80) / 2,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF3E2723)
                        : const Color(0xFF3E2723).withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF3E2723)
                          : Colors.grey[200]!,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(m.$3,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF3E2723),
                          size: 28),
                      const SizedBox(height: 6),
                      Text(m.$2,
                          style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF3E2723))),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCashForm(int total) {
    final change = _amountReceived - total;
    final isShort = _amountReceived > 0 && _amountReceived < total;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
              Icon(Icons.money_rounded,
                  color: const Color(0xFF3E2723), size: 20),
              const SizedBox(width: 8),
              Text('Pembayaran Tunai',
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF3E2723))),
            ],
          ),
          const SizedBox(height: 16),
          _cashRow('Total Pesanan', Formatters.currency(total),
              const Color(0xFF3E2723), true),
          const SizedBox(height: 12),
          Text('Uang Diterima',
              style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700])),
          const SizedBox(height: 6),
          TextField(
            controller: _cashAmountController,
            keyboardType: TextInputType.number,
            style: GoogleFonts.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF3E2723)),
            decoration: InputDecoration(
              prefixText: 'Rp ',
              prefixStyle: GoogleFonts.dmSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3E2723)),
              hintText: '0',
              hintStyle: GoogleFonts.dmSans(
                  fontSize: 18,
                  color: Colors.grey[300],
                  fontWeight: FontWeight.w700),
              filled: true,
              fillColor: const Color(0xFF3E2723).withValues(alpha: 0.04),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF3E2723)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
            ),
            onChanged: (v) {
              setState(() {
                _amountReceived = int.tryParse(v.replaceAll('.', '')) ?? 0;
              });
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickNominals.map((nominal) {
              final isSelected = _amountReceived == nominal;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _amountReceived = nominal;
                    _cashAmountController.text =
                        NumberFormat('#,###', 'id_ID').format(nominal);
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF3E2723)
                        : const Color(0xFF3E2723).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF3E2723)
                          : Colors.grey[200]!,
                    ),
                  ),
                  child: Text(
                    Formatters.currency(nominal),
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF3E2723),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isShort
                  ? Colors.red[50]
                  : (_amountReceived >= total && _amountReceived > 0
                      ? Colors.green[50]
                      : Colors.grey[50]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      isShort
                          ? Icons.error_outline
                          : (_amountReceived >= total && _amountReceived > 0
                              ? Icons.check_circle_outline
                              : Icons.info_outline),
                      size: 20,
                      color: isShort
                          ? Colors.red[700]
                          : (_amountReceived >= total && _amountReceived > 0
                              ? Colors.green[700]
                              : Colors.grey[500]),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isShort
                          ? 'Uang Kurang'
                          : (change == 0 && _amountReceived >= total
                              ? 'Uang Pas'
                              : (_amountReceived > 0 ? 'Kembalian' : '')),
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isShort
                            ? Colors.red[700]
                            : (_amountReceived >= total && _amountReceived > 0
                                ? Colors.green[700]
                                : Colors.grey[500]),
                      ),
                    ),
                  ],
                ),
                Text(
                  isShort
                      ? 'Rp ${NumberFormat('#,###', 'id_ID').format(-change)}'
                      : (change > 0
                          ? 'Rp ${NumberFormat('#,###', 'id_ID').format(change)}'
                          : (change == 0 && _amountReceived >= total
                              ? 'Rp 0'
                              : '')),
                  style: GoogleFonts.dmSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isShort
                        ? Colors.red[700]
                        : (_amountReceived >= total && _amountReceived > 0
                            ? Colors.green[700]
                            : Colors.grey[500]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cashRow(String label, String value, Color color, bool bold) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.dmSans(
                fontSize: 14,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500)),
        Text(value,
            style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: color)),
      ],
    );
  }

  Widget _buildNotesField() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
          Text('Catatan (opsional)',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3E2723))),
          const SizedBox(height: 10),
          TextField(
            controller: _notesController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Tulis catatan pesanan...',
              hintStyle: GoogleFonts.dmSans(color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF3E2723)),
              ),
              contentPadding: const EdgeInsets.all(14),
            ),
            style: GoogleFonts.dmSans(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildPayButton(int total) {
    final isCash = _selectedPayment == PaymentMethod.cash;
    final canPay = !_isProcessing && (!isCash || _isCashValid);

    return GestureDetector(
      onTap: canPay ? () => _prosesPembayaran(total) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: const BoxConstraints(minWidth: 220),
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 15),
        decoration: BoxDecoration(
          color: canPay ? null : Colors.grey[300],
          gradient: canPay
              ? const LinearGradient(
                  colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                )
              : null,
          borderRadius: BorderRadius.circular(50),
          boxShadow: canPay
              ? [
                  BoxShadow(
                    color: const Color(0xFF3E2723).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: _isProcessing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Bayar ',
                        style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w700,
                            color: canPay ? Colors.white : Colors.grey[500],
                            fontSize: 16)),
                    Text(Formatters.currency(total),
                        style: GoogleFonts.playfairDisplay(
                            fontWeight: FontWeight.w700,
                            color: canPay
                                ? const Color(0xFFD4A04A)
                                : Colors.grey[400],
                            fontSize: 16)),
                  ],
                ),
        ),
      ),
    );
  }

  bool get _isCashValid =>
      _amountReceived > 0 && _amountReceived >= (ref.read(cartTotalProvider));

  Future<List<String>> _checkAvailability() async {
    final productService = ref.read(cashierProductProvider);
    final cart = ref.read(cartProvider);
    final unavailable = <String>[];

    try {
      final snapshot = await productService.getProducts().first;
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final product = CashierProduct.fromFirestore(data, doc.id);
        if (!product.tersedia) {
          final inCart = cart.any((item) => item.product.id == product.id);
          if (inCart) unavailable.add(product.nama);
        }
      }
    } catch (_) {}

    return unavailable;
  }

  Future<void> _prosesPembayaran(int total) async {
    if (_isProcessing) return;

    final activeShift = ref.read(activeShiftProvider);
    if (activeShift == null) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Shift Tidak Aktif',
                style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
            content: Text(
              'Anda harus membuka shift terlebih dahulu sebelum melakukan pembayaran.',
              style: GoogleFonts.dmSans(fontSize: 13),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Tutup',
                    style: GoogleFonts.dmSans(
                        color: const Color(0xFF3E2723),
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
      }
      return;
    }

    final unavailable = await _checkAvailability();
    if (unavailable.isNotEmpty) {
      setState(() => _isProcessing = false);
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Menu Tidak Tersedia',
                style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Beberapa menu sudah tidak tersedia. Silakan hapus dari pesanan.',
                  style: GoogleFonts.dmSans(fontSize: 13),
                ),
                const SizedBox(height: 12),
                ...unavailable.map((name) => Padding(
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
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Tutup',
                    style: GoogleFonts.dmSans(
                        color: const Color(0xFF3E2723),
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
      }
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final transactionService = ref.read(cashierTransactionProvider);
      final cart = ref.read(cartProvider);
      final activeOrder = ref.read(activeOrderProvider);

      final items = cart
          .map((item) => {
                'productId': item.product.id,
                'nama': item.product.nama,
                'harga': item.product.harga,
                'quantity': item.quantity,
                'subtotal': item.subtotal,
                'kategori': item.product.kategori,
              })
          .toList();

      final isCash = _selectedPayment == PaymentMethod.cash;
      final change = isCash ? _amountReceived - total : 0;

      debugPrint('[PAYMENT] Cart items: ${cart.length}');
      debugPrint('[PAYMENT] Total: $total');
      debugPrint('[PAYMENT] Payment method: ${_selectedPayment.label}');
      debugPrint('[PAYMENT] Amount received: $_amountReceived');
      debugPrint('[PAYMENT] Change: $change');
      debugPrint('[PAYMENT] User UID: ${ref.read(cashierAuthProvider).getCurrentUid()}');

      final result = await transactionService.createTransaction(
        items: items,
        subtotal: total,
        grandTotal: total,
        paymentMethod: _selectedPayment.label,
        notes: _notesController.text.trim(),
        customerName: activeOrder?.customerName,
        tableNumber: activeOrder?.orderType == 'takeaway' ? null : activeOrder?.tableNumber,
        orderType: activeOrder?.orderType,
        amountReceived: isCash ? _amountReceived : null,
        changeAmount: isCash ? change : null,
        shiftId: activeShift.id,
      );

      debugPrint('[PAYMENT] Transaction saved successfully');
      debugPrint('[PAYMENT] Invoice: ${result['invoice']}');
      debugPrint('[PAYMENT] TxID: ${result['txId']}');

      ref.read(cashierNotificationFeedbackProvider).paymentSuccess();

      ref.read(cartProvider.notifier).clear();
      ref.read(activeOrderProvider.notifier).clear();

      if (mounted) {
        debugPrint('[PAYMENT] Navigating to Payment Success Screen');
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => _PaymentSuccessScreen(
              invoice: result['invoice'] as String,
              orderId: result['orderId'] as String? ?? result['invoice'] as String,
              total: total,
              paymentMethod: _selectedPayment.label,
              dateTime: DateTime.now(),
              itemCount: items.length,
              amountReceived: isCash ? _amountReceived : null,
              changeAmount: isCash ? change : null,
            ),
          ),
          (route) => route.settings.name == '/kasir' || route.isFirst,
        );
      } else {
        debugPrint('[PAYMENT] Widget not mounted, cannot navigate to success screen');
      }
    } catch (e, stackTrace) {
      debugPrint('[PAYMENT ERROR] ===== PAYMENT FAILED =====');
      debugPrint('[PAYMENT ERROR] Exception type: ${e.runtimeType}');
      debugPrint('[PAYMENT ERROR] Message: $e');
      debugPrint('[PAYMENT ERROR] Stack trace: $stackTrace');
      if (e is FirebaseException) {
        debugPrint('[PAYMENT ERROR] Firebase code: ${e.code}');
        debugPrint('[PAYMENT ERROR] Firebase message: ${e.message}');
      }

      setState(() {
        _isProcessing = false;
      });

      if (mounted) {
        String errorMessage;
        if (e is FirebaseException) {
          switch (e.code) {
            case 'permission-denied':
              errorMessage = 'Akses database ditolak. Hubungi admin untuk memeriksa Firestore Security Rules.';
              break;
            case 'unavailable':
              errorMessage = 'Layanan database tidak tersedia. Periksa koneksi internet.';
              break;
            case 'deadline-exceeded':
              errorMessage = 'Waktu koneksi database habis. Periksa koneksi internet.';
              break;
            default:
              errorMessage = 'Error database [${e.code}]: ${e.message}';
          }
        } else {
          errorMessage = 'Terjadi kesalahan: $e';
        }

        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Pembayaran Gagal',
                style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
            content: Text(errorMessage, style: GoogleFonts.dmSans(fontSize: 13)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Tutup',
                    style: GoogleFonts.dmSans(
                        color: const Color(0xFF3E2723),
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
      }
    }
  }
}

class _OrderIdPreview extends ConsumerWidget {
  const _OrderIdPreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionService = ref.watch(cashierTransactionProvider);
    return StreamBuilder<String>(
      stream: transactionService.watchNextOrderId(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const SizedBox.shrink();
        final orderId = snapshot.data;
        if (orderId == null) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFD4A04A).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text('Menyiapkan Order ID...',
                    style: GoogleFonts.dmSans(
                        fontSize: 12, color: const Color(0xFF3E2723))),
              ],
            ),
          );
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFD4A04A).withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: const Color(0xFFD4A04A).withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              const Icon(Icons.confirmation_number_rounded,
                  size: 18, color: Color(0xFFB8860B)),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order ID',
                      style: GoogleFonts.dmSans(
                          fontSize: 10,
                          color: const Color(0xFF3E2723)
                              .withValues(alpha: 0.6))),
                  Text(orderId,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: const Color(0xFF3E2723),
                      )),
                ],
              ),
              const Spacer(),
              const Icon(Icons.info_outline,
                  size: 14, color: Color(0xFFB8860B)),
            ],
          ),
        );
      },
    );
  }
}

class _PaymentSuccessScreen extends StatefulWidget {
  final String invoice;
  final String orderId;
  final int total;
  final String paymentMethod;
  final DateTime dateTime;
  final int itemCount;
  final int? amountReceived;
  final int? changeAmount;

  const _PaymentSuccessScreen({
    required this.invoice,
    required this.orderId,
    required this.total,
    required this.paymentMethod,
    required this.dateTime,
    required this.itemCount,
    this.amountReceived,
    this.changeAmount,
  });

  @override
  State<_PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<_PaymentSuccessScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scaleAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 1.0, curve: Curves.easeIn),
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 48),
                AnimatedBuilder(
                  animation: _scaleAnim,
                  builder: (context, child) => Transform.scale(
                    scale: _scaleAnim.value,
                    child: child,
                  ),
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withValues(alpha: 0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.check_circle_rounded,
                        color: Colors.green, size: 52),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Pembayaran Berhasil',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF3E2723),
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedBuilder(
                  animation: _fadeAnim,
                  builder: (context, child) => Opacity(
                    opacity: _fadeAnim.value,
                    child: child,
                  ),
                  child: Text(
                    'Pesanan berhasil diproses',
                    style: GoogleFonts.dmSans(
                      color: Colors.grey[500],
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                AnimatedBuilder(
                  animation: _fadeAnim,
                  builder: (context, child) => Opacity(
                    opacity: _fadeAnim.value,
                    child: child,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _SuccessDetailRow(
                          icon: Icons.confirmation_number_rounded,
                          label: 'Order ID',
                          value: widget.orderId,
                        ),
                        const Divider(height: 24),
                        _SuccessDetailRow(
                          icon: Icons.monetization_on_rounded,
                          label: 'Total Pembayaran',
                          value: Formatters.currency(widget.total),
                          valueStyle: GoogleFonts.playfairDisplay(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFD4A04A),
                          ),
                        ),
                        const Divider(height: 24),
                        _SuccessDetailRow(
                          icon: Icons.payment_rounded,
                          label: 'Metode Pembayaran',
                          value: widget.paymentMethod,
                        ),
                        if (widget.amountReceived != null) ...[
                          const Divider(height: 24),
                          _SuccessDetailRow(
                            icon: Icons.money_rounded,
                            label: 'Uang Diterima',
                            value: Formatters.currency(widget.amountReceived!),
                          ),
                        ],
                        if (widget.changeAmount != null) ...[
                          const Divider(height: 24),
                          _SuccessDetailRow(
                            icon: Icons.receipt_long_rounded,
                            label: 'Kembalian',
                            value: Formatters.currency(widget.changeAmount!),
                          ),
                        ],
                        const Divider(height: 24),
                        _SuccessDetailRow(
                          icon: Icons.access_time_rounded,
                          label: 'Waktu',
                          value: Formatters.dateTime(widget.dateTime),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                AnimatedBuilder(
                  animation: _fadeAnim,
                  builder: (context, child) => Opacity(
                    opacity: _fadeAnim.value,
                    child: child,
                  ),
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                        ),
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF3E2723)
                                .withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.home_rounded,
                              color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Kembali ke Dashboard',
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
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SuccessDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final TextStyle? valueStyle;

  const _SuccessDetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF3E2723).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
          ),
          child:
              Icon(icon, color: const Color(0xFF3E2723), size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.dmSans(
                      fontSize: 11, color: Colors.grey[500])),
              const SizedBox(height: 2),
              Text(
                value,
                style: valueStyle ??
                    GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF3E2723),
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
