import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../utils/formatters.dart';
import '../helpers/invoice_helper.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import '../providers/cashier_provider.dart';

class CashierDetailScreen extends ConsumerStatefulWidget {
  final CashierTransaction transaction;

  const CashierDetailScreen({super.key, required this.transaction});

  @override
  ConsumerState<CashierDetailScreen> createState() =>
      _CashierDetailScreenState();
}

class _CashierDetailScreenState extends ConsumerState<CashierDetailScreen> {
  final _service = CashierTransactionService();
  late String _docId;
  late CashierTransaction _tx;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _docId = widget.transaction.id;
    _tx = widget.transaction;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Transaksi'),
      ),
      body: StreamBuilder<CashierTransaction?>(
        stream: _service.getTransactionById(_docId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final tx = snapshot.data;
          if (tx == null) {
            return const Center(child: Text('Transaksi tidak ditemukan'));
          }

          _tx = tx;
          final currencyFmt = NumberFormat('#,###', 'id_ID');

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              StatusBanner(tx: tx, currencyFmt: currencyFmt),
              const SizedBox(height: 16),
              InfoSection(tx: tx, currencyFmt: currencyFmt),
              const SizedBox(height: 16),
              ItemsSection(tx: tx, currencyFmt: currencyFmt),
              if (tx.status != 'completed') ...[
                const SizedBox(height: 16),
                RefundSection(tx: tx, currencyFmt: currencyFmt),
              ],
              const SizedBox(height: 24),
              ActionButtons(
                tx: tx,
                isLoading: _isLoading,
                onPrint: _printInvoice,
                onRefund: tx.canRefund ? _chooseRefundType : null,
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Future<void> _printInvoice() async {
    try {
      final printerState = ref.read(cashierPrinterProvider);
      if (printerState.isConnected) {
        final printed = await ref
            .read(cashierPrinterProvider.notifier)
            .printInvoice(_tx);
        if (printed) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Invoice dikirim ke printer.'),
                backgroundColor: Colors.green,
              ),
            );
          }
          return;
        }
      }
      final settingsNotifier =
          ref.read(cashierInvoiceSettingsProvider.notifier);
      await settingsNotifier.ensureLoaded();
      await CashierInvoiceHelper.printInvoice(
          _tx, ref.read(cashierInvoiceSettingsProvider));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mencetak: $e')),
        );
      }
    }
  }

  Future<void> _chooseRefundType() async {
    final type = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pilih Tipe Refund'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.money_off, color: Colors.red[700]),
              title: const Text('Full Refund'),
              subtitle: const Text('Kembalikan semua item'),
              onTap: () => Navigator.pop(ctx, 'full'),
            ),
            ListTile(
              leading: Icon(Icons.compare_arrows, color: Colors.orange[700]),
              title: const Text('Partial Refund'),
              subtitle: const Text('Pilih item & jumlah'),
              onTap: () => Navigator.pop(ctx, 'partial'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
        ],
      ),
    );

    if (type == null) return;

    if (type == 'full') {
      await _processFullRefund();
    } else {
      await _processPartialRefund();
    }
  }

  Future<void> _processFullRefund() async {
    final currencyFmt = NumberFormat('#,###', 'id_ID');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Full Refund'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
                  Text('Transaksi: ${_tx.displayId}'),
              const SizedBox(height: 8),
              Text('Total: Rp ${currencyFmt.format(_tx.grandTotal)}'),
              const SizedBox(height: 8),
              Text(
                'Anda akan mengembalikan dana sebesar Rp ${currencyFmt.format(_tx.remainingAmount)} '
                'kepada pelanggan.',
              ),
              const SizedBox(height: 16),
              Text(
                'Tindakan ini tidak dapat dibatalkan.',
                style: TextStyle(
                  color: Colors.red[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Konfirmasi Refund'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => _RefundReasonDialog(),
    );

    if (reason == null || reason.trim().isEmpty) return;

    setState(() => _isLoading = true);
    try {
      await _service.processRefund(
        txId: _docId,
        type: 'full',
        reason: reason.trim(),
      );
      ref.read(cashierNotificationFeedbackProvider).refundSuccess();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengembalian dana berhasil'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _processPartialRefund() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => _PartialRefundDialog(tx: _tx),
    );

    if (result == null) return;

    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => _RefundReasonDialog(),
    );

    if (reason == null || reason.trim().isEmpty) return;

    setState(() => _isLoading = true);
    try {
      await _service.processRefund(
        txId: _docId,
        type: 'partial',
        reason: reason.trim(),
        refundItems: result['items'] as List<Map<String, dynamic>>?,
      );
      ref.read(cashierNotificationFeedbackProvider).refundSuccess();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengembalian dana berhasil'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class StatusBanner extends StatelessWidget {
  final CashierTransaction tx;
  final NumberFormat currencyFmt;

  const StatusBanner({super.key, required this.tx, required this.currencyFmt});

  @override
  Widget build(BuildContext context) {
    final isPartiallyRefunded = tx.status == 'partially_refunded';
    final isRefunded = tx.status == 'refunded';

    final Color bgColor;
    final Color fgColor;
    final IconData icon;
    final String label;
    final String sublabel;

    if (isPartiallyRefunded) {
      bgColor = Colors.orange[50]!;
      fgColor = Colors.orange[800]!;
      icon = Icons.compare_arrows;
      label = 'DIREFUND SEBAGIAN';
      sublabel = 'Sisa: Rp ${currencyFmt.format(tx.remainingAmount)}';
    } else if (isRefunded) {
      bgColor = Colors.red[50]!;
      fgColor = Colors.red[700]!;
      icon = Icons.money_off;
      label = 'DIREFUND';
      sublabel = 'Total: Rp ${currencyFmt.format(tx.grandTotal)}';
    } else {
      bgColor = Colors.green[50]!;
      fgColor = Colors.green[700]!;
      icon = Icons.check_circle;
      label = 'LUNAS';
      sublabel = 'Total: Rp ${currencyFmt.format(tx.grandTotal)}';
    }

    return Card(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: fgColor, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: fgColor,
                    ),
                  ),
                  Text(
                    sublabel,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: fgColor,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              tx.paymentMethod,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InfoSection extends StatelessWidget {
  final CashierTransaction tx;
  final NumberFormat currencyFmt;

  const InfoSection({super.key, required this.tx, required this.currencyFmt});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Transaksi',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
              _infoRow('Order ID', tx.displayId),
            _infoRow('Tanggal', Formatters.dateTime(tx.createdAt)),
            if (tx.customerName != null)
              _infoRow('Customer', tx.customerName!),
            if (tx.tableNumber != null && tx.orderType != 'takeaway')
              _infoRow('Meja', tx.tableNumber!),
            if (tx.orderType != null)
              _infoRow('Tipe', tx.orderType == 'takeaway' ? 'Takeaway' : 'Dine-in'),
            if (tx.cashierName != null)
              _infoRow('Kasir', tx.cashierName!),
            if (tx.notes.isNotEmpty)
              _infoRow('Catatan', tx.notes),
            if (tx.amountReceived != null)
              _infoRow('Uang Diterima', 'Rp ${currencyFmt.format(tx.amountReceived)}'),
            if (tx.changeAmount != null)
              _infoRow('Kembalian', 'Rp ${currencyFmt.format(tx.changeAmount)}'),
            if (tx.shiftId != null)
              _infoRow('Shift ID', '#${tx.shiftId!.substring(0, 8).toUpperCase()}'),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.inter(
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class ItemsSection extends StatelessWidget {
  final CashierTransaction tx;
  final NumberFormat currencyFmt;

  const ItemsSection({super.key, required this.tx, required this.currencyFmt});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Item Pesanan',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...tx.items.map(
              (item) {
                final hasRefund = item.refundedQuantity > 0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nama,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${currencyFmt.format(item.harga)} x ${item.quantity}',
                              style: GoogleFonts.inter(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                            if (hasRefund)
                              Text(
                                'Direfund: ${item.refundedQuantity}',
                                style: GoogleFonts.inter(
                                  color: Colors.red[400],
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Rp ${currencyFmt.format(item.subtotal)}',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (hasRefund)
                            Text(
                              'Refund: Rp ${currencyFmt.format(item.harga * item.refundedQuantity)}',
                              style: GoogleFonts.inter(
                                color: Colors.red[400],
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const Divider(),
            if (tx.discount != null && tx.discount! > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subtotal',
                      style: GoogleFonts.inter(color: Colors.grey[600]),
                    ),
                    Text('Rp ${currencyFmt.format(tx.subtotal)}'),
                  ],
                ),
              ),
            if (tx.discount != null && tx.discount! > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Diskon',
                      style: GoogleFonts.inter(color: Colors.grey[600]),
                    ),
                    Text(
                      '-Rp ${currencyFmt.format(tx.discount!)}',
                      style: GoogleFonts.inter(color: Colors.red[600]),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Rp ${currencyFmt.format(tx.grandTotal)}',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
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

class RefundSection extends StatelessWidget {
  final CashierTransaction tx;
  final NumberFormat currencyFmt;

  const RefundSection({super.key, required this.tx, required this.currencyFmt});

  bool get _isPartial => tx.status == 'partially_refunded';

  @override
  Widget build(BuildContext context) {
    final bgColor = (_isPartial ? Colors.orange[50] : Colors.red[50])!;
    final fgColor = (_isPartial ? Colors.orange[800] : Colors.red[700])!;

    return Card(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                    _isPartial ? Icons.compare_arrows : Icons.money_off,
                    color: fgColor,
                    size: 20),
                const SizedBox(width: 8),
                Text(
                  _isPartial
                      ? 'Riwayat Refund Sebagian'
                      : 'Informasi Refund',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: fgColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (tx.refundHistory.isNotEmpty)
              ...tx.refundHistory.asMap().entries.map(
                    (entry) => _buildRefundRecord(entry.value, entry.key, fgColor),
                  )
            else ...[
              _refundRow('Alasan', tx.refundReason ?? '-', fgColor),
              _refundRow(
                'Tanggal Refund',
                tx.refundedAt != null
                    ? Formatters.dateTime(tx.refundedAt)
                    : '-',
                fgColor,
              ),
              _refundRow('Direfund oleh', tx.refundedByDisplay ?? '-', fgColor),
              _refundRow(
                'Jumlah Refund',
                'Rp ${currencyFmt.format(tx.refundAmount ?? tx.grandTotal)}',
                fgColor,
              ),
            ],
            if (_isPartial) ...[
              const Divider(),
              _refundRow('Total Direfund', 'Rp ${currencyFmt.format(tx.totalRefunded)}', fgColor, labelWidth: 130),
              _refundRow('Sisa Tagihan', 'Rp ${currencyFmt.format(tx.remainingAmount)}', fgColor, labelWidth: 130),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRefundRecord(RefundRecord record, int index, Color fgColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (index > 0) const Divider(),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: fgColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Refund #${index + 1} (${record.type == 'full' ? 'Full' : 'Partial'})',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _refundRow('Alasan', record.reason, fgColor),
          _refundRow('Tanggal', Formatters.dateTime(record.createdAt), fgColor),
          _refundRow('Oleh', record.processedByName, fgColor),
          ...record.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(left: 16, top: 2),
              child: Text(
                '- ${item.nama} x${item.quantity} (Rp ${currencyFmt.format(item.subtotal)})',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[700]),
              ),
            ),
          ),
          _refundRow('Jumlah', 'Rp ${currencyFmt.format(record.amount)}', fgColor),
        ],
      ),
    );
  }

  Widget _refundRow(String label, String value, Color fgColor, {double labelWidth = 110}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: labelWidth,
            child: Text(
              label,
              style: GoogleFonts.inter(
                color: fgColor,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class ActionButtons extends StatelessWidget {
  final CashierTransaction tx;
  final bool isLoading;
  final VoidCallback onPrint;
  final VoidCallback? onRefund;

  const ActionButtons({
    super.key,
    required this.tx,
    required this.isLoading,
    required this.onPrint,
    this.onRefund,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton.icon(
            onPressed: onPrint,
            icon: const Icon(Icons.print),
            label: const Text('Cetak Invoice'),
          ),
        ),
        if (onRefund != null) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: isLoading ? null : onRefund,
              icon: const Icon(Icons.money_off, color: Colors.red),
              label: const Text(
                'Pengembalian Dana',
                style: TextStyle(color: Colors.red),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PartialRefundDialog extends StatefulWidget {
  final CashierTransaction tx;

  const _PartialRefundDialog({required this.tx});

  @override
  State<_PartialRefundDialog> createState() => _PartialRefundDialogState();
}

class _PartialRefundDialogState extends State<_PartialRefundDialog> {
  late Map<String, int> _quantities;
  final _currencyFmt = NumberFormat('#,###', 'id_ID');

  @override
  void initState() {
    super.initState();
    _quantities = {};
    for (final item in widget.tx.items) {
      final remaining = item.quantity - item.refundedQuantity;
      if (remaining > 0) {
        _quantities[item.productId] = 0;
      }
    }
  }

  int get _totalRefundAmount {
    int total = 0;
    for (final item in widget.tx.items) {
      final qty = _quantities[item.productId] ?? 0;
      if (qty > 0) {
        total += item.harga * qty;
      }
    }
    return total;
  }

  bool get _hasSelection => _quantities.values.any((q) => q > 0);

  @override
  Widget build(BuildContext context) {
    final availableItems =
        widget.tx.items.where((i) => i.remainingQuantity > 0).toList();

    return AlertDialog(
      title: const Text('Partial Refund'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Pilih item dan jumlah yang akan direfund',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            if (availableItems.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Semua item sudah direfund penuh',
                  style: GoogleFonts.inter(color: Colors.grey),
                ),
              )
            else
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...availableItems.map((item) => _buildItemRow(item)),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Refund',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Rp ${_currencyFmt.format(_totalRefundAmount)}',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.red[700],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _hasSelection
              ? () {
                  final items = _quantities.entries
                      .where((e) => e.value > 0)
                      .map((e) => {
                            'productId': e.key,
                            'quantity': e.value,
                          })
                      .toList();
                  Navigator.pop(context, {'items': items});
                }
              : null,
          child: const Text('Lanjutkan'),
        ),
      ],
    );
  }

  Widget _buildItemRow(TransactionItem item) {
    final qty = _quantities[item.productId] ?? 0;
    final maxQty = item.remainingQuantity;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                ),
                Text(
                  '${_currencyFmt.format(item.harga)} x ${item.quantity} (sisa: $maxQty)',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: qty > 0
                    ? () => setState(() => _quantities[item.productId] = qty - 1)
                    : null,
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32),
              ),
              SizedBox(
                width: 32,
                child: Text(
                  '$qty',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: qty < maxQty
                    ? () => setState(() => _quantities[item.productId] = qty + 1)
                    : null,
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RefundReasonDialog extends StatefulWidget {
  @override
  State<_RefundReasonDialog> createState() => _RefundReasonDialogState();
}

class _RefundReasonDialogState extends State<_RefundReasonDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Alasan Pengembalian Dana'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'Masukkan alasan refund...',
          border: OutlineInputBorder(),
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Proses Refund'),
        ),
      ],
    );
  }
}
