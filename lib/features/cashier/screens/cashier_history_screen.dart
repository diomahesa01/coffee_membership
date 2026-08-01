import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../utils/formatters.dart';
import '../models/transaction_model.dart';
import '../providers/cashier_provider.dart';
import '../services/transaction_service.dart';
import 'cashier_detail_screen.dart';

class CashierHistoryScreen extends ConsumerStatefulWidget {
  final VoidCallback? onBack;

  const CashierHistoryScreen({super.key, this.onBack});

  @override
  ConsumerState<CashierHistoryScreen> createState() =>
      _CashierHistoryScreenState();
}

class _CashierHistoryScreenState extends ConsumerState<CashierHistoryScreen> {
  int _retryKey = 0;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionService = ref.read(cashierTransactionProvider);

    return Container(
      color: const Color(0xFFFDF6EE),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeader(),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: _buildTodaySummary(transactionService),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _searchQuery = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Cari Order ID, invoice, atau nama pelanggan',
                  hintStyle: GoogleFonts.dmSans(fontSize: 13, color: Colors.grey),
                  prefixIcon:
                      const Icon(Icons.search_rounded, color: Color(0xFF3E2723)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded,
                              size: 18, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        BorderSide(color: Colors.grey[200]!, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                        color: Color(0xFFD4A04A), width: 1.5),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text('Riwayat Transaksi',
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF3E2723))),
            ),
          ),
          _buildTransactionList(transactionService),
        ],
      ),
    );
  }

  Widget _buildTransactionList(CashierTransactionService service) {
    return StreamBuilder<List<CashierTransaction>>(
      key: ValueKey('tx_list_$_retryKey'),
      stream: service.getTransactions(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final error = snapshot.error;
          debugPrint('[HISTORY ERROR] ===== HISTORY LOAD FAILED =====');
          debugPrint('[HISTORY ERROR] Exception type: ${error.runtimeType}');
          debugPrint('[HISTORY ERROR] Message: $error');
          if (error is FirebaseException) {
            debugPrint('[HISTORY ERROR] Firebase code: ${error.code}');
            debugPrint('[HISTORY ERROR] Firebase message: ${error.message}');
          }

          String errorText;
          if (error is FirebaseException) {
            switch (error.code) {
              case 'permission-denied':
                errorText = 'Akses riwayat transaksi ditolak.\nHubungi admin.';
                break;
              case 'failed-precondition':
                errorText = 'Database transaksi perlu konfigurasi index.\nHubungi admin dan buat composite index di Firebase Console.';
                break;
              case 'unavailable':
                errorText = 'Layanan database tidak tersedia.\nPeriksa koneksi internet.';
                break;
              default:
                errorText = 'Error database [${error.code}].\nHubungi admin.';
            }
          } else {
            errorText = 'Terjadi kesalahan saat memuat riwayat transaksi.';
          }

          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 56, color: Colors.red[300]),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      errorText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(
                          color: Colors.grey, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => setState(() => _retryKey++),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3E2723),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text('Coba Lagi',
                          style: GoogleFonts.dmSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final transactions = snapshot.data ?? [];
        if (transactions.isEmpty) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded,
                      size: 56, color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  Text('Belum ada riwayat transaksi',
                      style: GoogleFonts.dmSans(color: Colors.grey)),
                ],
              ),
            ),
          );
        }

        final filtered = _searchQuery.isEmpty
            ? transactions
            : transactions.where((tx) {
                final orderId = tx.displayId.toLowerCase();
                final customer = (tx.customerName ?? '').toLowerCase();
                return orderId.contains(_searchQuery) ||
                    customer.contains(_searchQuery);
              }).toList();

        if (filtered.isEmpty) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off_rounded,
                      size: 56, color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  Text('Transaksi tidak ditemukan',
                      style: GoogleFonts.dmSans(color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text('Coba cek kembali Order ID yang dicari',
                      style: GoogleFonts.dmSans(
                          fontSize: 12, color: Colors.grey[400])),
                ],
              ),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final tx = filtered[index];
              return _TransactionCard(
                tx: tx,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CashierDetailScreen(transaction: tx),
                    ),
                  );
                },
              );
            },
            childCount: filtered.length,
          ),
        );
      },
    );
  }

  Widget _buildTodaySummary(CashierTransactionService service) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: service.getTodaySummary(),
      builder: (context, snapshot) {
        final data = snapshot.data ?? {};
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3E2723).withValues(alpha: 0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              _todayStat(
                  '${data['count'] ?? 0}', 'Transaksi',
                  Icons.receipt_long_rounded),
              Container(
                  width: 1,
                  height: 40,
                  color: Colors.white.withValues(alpha: 0.2)),
              _todayStat(
                  Formatters.currency(data['total'] ?? 0),
                  'Pendapatan',
                  Icons.monetization_on_rounded),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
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
          GestureDetector(
            onTap: widget.onBack,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: const Icon(Icons.arrow_back_rounded,
                  color: Colors.white, size: 24),
            ),
          ),
          Text(
            'Riwayat Transaksi',
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Daftar transaksi yang telah diproses',
            style: GoogleFonts.dmSans(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _todayStat(String value, String label, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.7), size: 20),
          const SizedBox(height: 6),
          Text(value,
              style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16)),
          Text(label,
              style: GoogleFonts.dmSans(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 11)),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final CashierTransaction tx;
  final VoidCallback? onTap;

  const _TransactionCard({required this.tx, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRefunded = tx.status == 'refunded';
    final isPartial = tx.status == 'partially_refunded';

    final Color statusBg;
    final Color statusColor;
    final IconData statusIcon;
    final String statusLabel;

    if (isPartial) {
      statusBg = Colors.orange[50]!;
      statusColor = Colors.orange[800]!;
      statusIcon = Icons.compare_arrows;
      statusLabel = 'Direfund Sebagian';
    } else if (isRefunded) {
      statusBg = Colors.red[50]!;
      statusColor = Colors.red;
      statusIcon = Icons.money_off;
      statusLabel = 'Direfund';
    } else {
      statusBg = Colors.green[50]!;
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
      statusLabel = 'Selesai';
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.confirmation_number_rounded,
                        size: 14, color: Color(0xFFB8860B)),
                    const SizedBox(width: 6),
                    Text(tx.displayId,
                        style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            letterSpacing: 0.3,
                            color: const Color(0xFF3E2723))),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 12, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: GoogleFonts.dmSans(
                            fontSize: 10,
                            color: statusColor,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(Formatters.currency(tx.grandTotal),
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF3E2723))),
                const Spacer(),
                Text('${tx.itemCount} item',
                    style: GoogleFonts.dmSans(
                        fontSize: 11, color: Colors.grey)),
              ],
            ),
            if (tx.customerName != null || tx.tableNumber != null || tx.orderType != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    if (tx.customerName != null) ...[
                      Icon(Icons.person_rounded,
                          size: 13, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text(tx.customerName!,
                          style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF3E2723))),
                      const SizedBox(width: 12),
                    ],
                    if (tx.tableNumber != null && tx.orderType != 'takeaway') ...[
                      Icon(Icons.table_restaurant_rounded,
                          size: 13, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text('Meja ${tx.tableNumber}',
                          style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF3E2723))),
                      const SizedBox(width: 12),
                    ],
                    if (tx.orderType == 'takeaway') ...[
                      Icon(Icons.shopping_bag_rounded,
                          size: 13, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text('Takeaway',
                          style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF3E2723))),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.payment_rounded,
                    size: 14, color: Colors.grey[400]),
                const SizedBox(width: 6),
                Text(tx.paymentMethod,
                    style: GoogleFonts.dmSans(
                        fontSize: 11, color: Colors.grey)),
                const SizedBox(width: 16),
                Icon(Icons.access_time_rounded,
                    size: 14, color: Colors.grey[400]),
                const SizedBox(width: 6),
                Text(Formatters.dateTime(tx.createdAt),
                    style: GoogleFonts.dmSans(
                        fontSize: 11, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
