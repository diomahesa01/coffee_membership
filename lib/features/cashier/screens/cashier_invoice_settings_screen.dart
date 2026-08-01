import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printing/printing.dart';
import '../../../theme/app_theme.dart';
import '../helpers/invoice_helper.dart';
import '../models/transaction_model.dart';
import '../providers/cashier_provider.dart';

class CashierInvoiceSettingsScreen extends ConsumerStatefulWidget {
  const CashierInvoiceSettingsScreen({super.key});

  @override
  ConsumerState<CashierInvoiceSettingsScreen> createState() =>
      _CashierInvoiceSettingsScreenState();
}

class _CashierInvoiceSettingsScreenState
    extends ConsumerState<CashierInvoiceSettingsScreen> {
  final _shopNameController = TextEditingController();
  final _shopAddressController = TextEditingController();
  final _wifiPasswordController = TextEditingController();
  final _instagramController = TextEditingController();
  final _footerController = TextEditingController();
  String? _shopNameError;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    await ref
        .read(cashierInvoiceSettingsProvider.notifier)
        .ensureLoaded();
    if (!mounted) return;
    final settings = ref.read(cashierInvoiceSettingsProvider);
    _shopNameController.text = settings.shopName;
    _shopAddressController.text = settings.shopAddress;
    _wifiPasswordController.text = settings.wifiPassword;
    _instagramController.text = settings.instagram;
    _footerController.text = settings.footer;
    setState(() => _initialized = true);
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _shopAddressController.dispose();
    _wifiPasswordController.dispose();
    _instagramController.dispose();
    _footerController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    ref.read(cashierInvoiceSettingsProvider.notifier).updateInfo(
          shopName: _shopNameController.text,
          shopAddress: _shopAddressController.text,
          wifiPassword: _wifiPasswordController.text,
          instagram: _instagramController.text,
          footer: _footerController.text,
        );
    if (_shopNameError != null) {
      setState(() => _shopNameError = null);
    }
  }

  Future<void> _onSave() async {
    final name = _shopNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _shopNameError = 'Nama Coffee Shop tidak boleh kosong');
      _showSnack('Nama Coffee Shop tidak boleh kosong', isError: true);
      return;
    }
    await ref.read(cashierInvoiceSettingsProvider.notifier).save();
    if (mounted) {
      _showSnack('Pengaturan invoice berhasil disimpan.');
    }
  }

  Future<void> _onReset() async {
    await ref.read(cashierInvoiceSettingsProvider.notifier).reset();
    if (!mounted) return;
    final settings = ref.read(cashierInvoiceSettingsProvider);
    _shopNameController.text = settings.shopName;
    _shopAddressController.text = settings.shopAddress;
    _wifiPasswordController.text = settings.wifiPassword;
    _instagramController.text = settings.instagram;
    _footerController.text = settings.footer;
    setState(() => _shopNameError = null);
    _showSnack('Pengaturan dikembalikan ke nilai awal.');
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(message, style: GoogleFonts.dmSans(fontSize: 13)),
              ),
            ],
          ),
          backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
  }

  void _showPreview() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _InvoicePreviewSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(cashierInvoiceSettingsProvider);
    if (!_initialized) {
      return Scaffold(
        backgroundColor: context.cashierBackground,
        body: Center(
            child: CircularProgressIndicator(color: context.cashierText)),
      );
    }

    return Scaffold(
      backgroundColor: context.cashierBackground,
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          _buildHeader(context),
          _sectionLabel('INFORMASI TOKO'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _FormCard(
              children: [
                _textField(
                  controller: _shopNameController,
                  label: 'Nama Coffee Shop',
                  hint: 'Coffee Shop',
                  icon: Icons.storefront_rounded,
                  errorText: _shopNameError,
                ),
                const SizedBox(height: 16),
                _textField(
                  controller: _shopAddressController,
                  label: 'Alamat',
                  hint: 'Jl. Ahmad Yani No. 20\nPayakumbuh',
                  icon: Icons.location_on_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                _textField(
                  controller: _wifiPasswordController,
                  label: 'Password WiFi',
                  hint: 'kopisantai123',
                  icon: Icons.wifi_rounded,
                ),
                const SizedBox(height: 16),
                _textField(
                  controller: _instagramController,
                  label: 'Instagram',
                  hint: '@coffeeshop',
                  icon: Icons.camera_alt_outlined,
                ),
              ],
            ),
          ),
          _sectionLabel('FOOTER'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _FormCard(
              children: [
                _textField(
                  controller: _footerController,
                  label: 'Pesan Penutup',
                  hint: 'Terima kasih telah berkunjung ☕️',
                  icon: Icons.favorite_outline_rounded,
                  maxLines: 2,
                ),
              ],
            ),
          ),
          _sectionLabel('OPSI TAMPILAN INVOICE'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _ToggleCard(
                  icon: Icons.image_rounded,
                  title: 'Tampilkan Logo',
                  subtitle: 'Logo Coffee Shop tampil di bagian atas invoice.',
                  value: settings.showLogo,
                  onChanged: (v) => ref
                      .read(cashierInvoiceSettingsProvider.notifier)
                      .setShowLogo(v),
                ),
                const SizedBox(height: 12),
                _ToggleCard(
                  icon: Icons.table_restaurant_rounded,
                  title: 'Tampilkan Nomor Meja',
                  subtitle: 'Hanya untuk transaksi Dine In.',
                  value: settings.showTableNumber,
                  onChanged: (v) => ref
                      .read(cashierInvoiceSettingsProvider.notifier)
                      .setShowTableNumber(v),
                ),
                const SizedBox(height: 12),
                _ToggleCard(
                  icon: Icons.person_rounded,
                  title: 'Tampilkan Nama Customer',
                  subtitle: 'Untuk transaksi Take Away atau jika tersedia.',
                  value: settings.showCustomerName,
                  onChanged: (v) => ref
                      .read(cashierInvoiceSettingsProvider.notifier)
                      .setShowCustomerName(v),
                ),
                const SizedBox(height: 12),
                _ToggleCard(
                  icon: Icons.badge_rounded,
                  title: 'Tampilkan Nama Kasir',
                  subtitle: 'Nama kasir yang melayani transaksi.',
                  value: settings.showCashierName,
                  onChanged: (v) => ref
                      .read(cashierInvoiceSettingsProvider.notifier)
                      .setShowCashierName(v),
                ),
                const SizedBox(height: 12),
                _ToggleCard(
                  icon: Icons.payments_rounded,
                  title: 'Tampilkan Metode Pembayaran',
                  subtitle: 'Tunai, QRIS, Debit, atau Transfer.',
                  value: settings.showPaymentMethod,
                  onChanged: (v) => ref
                      .read(cashierInvoiceSettingsProvider.notifier)
                      .setShowPaymentMethod(v),
                ),
                const SizedBox(height: 12),
                _ToggleCard(
                  icon: Icons.qr_code_2_rounded,
                  title: 'Tampilkan QR Code',
                  subtitle: 'QR berisi Order ID transaksi.',
                  value: settings.showQrCode,
                  onChanged: (v) => ref
                      .read(cashierInvoiceSettingsProvider.notifier)
                      .setShowQrCode(v),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: FilledButton.icon(
              onPressed: _showPreview,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD4A04A),
                foregroundColor: const Color(0xFF3E2723),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.visibility_rounded),
              label: Text(
                'Preview Invoice',
                style: GoogleFonts.dmSans(
                    fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: FilledButton.icon(
              onPressed: _onSave,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF3E2723),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.save_rounded),
              label: Text(
                'Simpan',
                style: GoogleFonts.dmSans(
                    fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: OutlinedButton.icon(
              onPressed: _onReset,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB85042),
                side: const BorderSide(color: Color(0xFFB85042)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text(
                'Reset ke Default',
                style: GoogleFonts.dmSans(
                    fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          color: context.cashierMuted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
                child: const Icon(Icons.receipt_long_rounded,
                    color: Color(0xFFD4A04A), size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pengaturan Invoice',
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Atur tampilan invoice yang dicetak',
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

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? errorText,
  }) {
    return TextField(
      controller: controller,
      onChanged: (_) => _onTextChanged(),
      maxLines: maxLines,
      style: GoogleFonts.dmSans(fontSize: 14, color: context.cashierText),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFFD4A04A)),
        filled: true,
        fillColor: context.cashierField,
        labelStyle: GoogleFonts.dmSans(
            fontSize: 13, color: context.cashierMuted),
        hintStyle: GoogleFonts.dmSans(
            fontSize: 13, color: context.cashierFaint),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: context.cashierDivider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD4A04A), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.red.shade400),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final List<Widget> children;

  const _FormCard({required this.children});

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
        children: children,
      ),
    );
  }
}

class _ToggleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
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
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.cashierText.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: context.cashierText),
          ),
          const SizedBox(width: 14),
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
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: context.cashierMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFFD4A04A),
            activeTrackColor: const Color(0xFFD4A04A).withValues(alpha: 0.45),
            inactiveThumbColor: context.cashierMuted,
            inactiveTrackColor: context.cashierDivider,
          ),
        ],
      ),
    );
  }
}

class _InvoicePreviewSheet extends ConsumerWidget {
  const _InvoicePreviewSheet();

  static CashierTransaction _sampleTransaction() {
    final now = DateTime.now();
    return CashierTransaction(
      id: 'preview',
      invoice: 'INV-20260731-0001',
      orderId: 'INV-20260731-0001',
      items: [
        TransactionItem(
            productId: 'p1', nama: 'Kopi Susu', harga: 20000,
            quantity: 1, subtotal: 20000),
        TransactionItem(
            productId: 'p2', nama: 'Taro', harga: 25000,
            quantity: 3, subtotal: 75000),
        TransactionItem(
            productId: 'p3', nama: 'Matcha', harga: 25000,
            quantity: 1, subtotal: 25000),
      ],
      subtotal: 120000,
      grandTotal: 110000,
      discount: 10000,
      paymentMethod: 'Tunai',
      status: 'completed',
      createdAt: now,
      cashierName: 'Kasir Demo',
      customerName: 'Budi',
      tableNumber: '5',
      orderType: 'dine_in',
      amountReceived: 150000,
      changeAmount: 40000,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(cashierInvoiceSettingsProvider);
    final tx = _sampleTransaction();

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: context.cashierBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4A04A).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.visibility_rounded,
                      color: Color(0xFFB8860B), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Preview Invoice',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: context.cashierText,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded,
                      color: context.cashierText),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Divider(color: context.cashierDivider),
          ),
          Expanded(
            child: FutureBuilder(
              key: ValueKey(settings),
              future: CashierInvoiceHelper.buildPdf(tx, settings),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(
                      child: CircularProgressIndicator(
                          color: context.cashierText));
                }
                return PdfPreview(
                  build: (_) async => snapshot.data!,
                  allowPrinting: true,
                  allowSharing: true,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
