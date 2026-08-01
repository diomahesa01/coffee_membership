import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../models/cashier_printer.dart';
import '../providers/cashier_provider.dart';

class CashierPrinterSettingsScreen extends ConsumerStatefulWidget {
  const CashierPrinterSettingsScreen({super.key});

  @override
  ConsumerState<CashierPrinterSettingsScreen> createState() =>
      _CashierPrinterSettingsScreenState();
}

class _CashierPrinterSettingsScreenState
    extends ConsumerState<CashierPrinterSettingsScreen> {
  List<CashierPrinter> _savedPrinters = const [];
  List<CashierPrinter> _foundPrinters = const [];
  bool _scanning = false;
  String _connectingAddress = '';

  @override
  void initState() {
    super.initState();
    _loadSavedPrinters();
  }

  Future<void> _loadSavedPrinters() async {
    final saved =
        await ref.read(cashierPrinterServiceProvider).loadSavedPrinters();
    if (mounted) setState(() => _savedPrinters = saved);
  }

  Future<void> _scanForPrinters() async {
    final service = ref.read(cashierPrinterServiceProvider);

    final permissionOk = await service.requestBluetoothPermissions();
    if (!permissionOk) {
      _showSnack('Izin Bluetooth ditolak. Periksa pengaturan izin aplikasi.',
          isError: true);
      return;
    }

    if (!await service.isBluetoothOn()) {
      if (!mounted) return;
      final enable = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Bluetooth Tidak Aktif',
              style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
          content: Text(
            'Bluetooth belum aktif.\nSilakan aktifkan Bluetooth terlebih dahulu.',
            style: GoogleFonts.dmSans(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Batal',
                  style: GoogleFonts.dmSans(color: Colors.grey)),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Aktifkan Bluetooth',
                  style: GoogleFonts.dmSans(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

      if (enable != true) return;
      final activated = await service.enableBluetooth();
      if (!activated) {
        _showSnack('Bluetooth tidak berhasil diaktifkan.', isError: true);
        return;
      }
    }

    setState(() {
      _scanning = true;
      _foundPrinters = const [];
    });

    try {
      final found = await service.scanPrinters();
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _foundPrinters = found;
      });

      if (found.isEmpty) {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Printer Tidak Ditemukan',
                style:
                    GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
            content: Text(
              'Tidak ada printer Bluetooth yang ditemukan.\n'
              'Pastikan printer dalam keadaan aktif dan siap dipasangkan.',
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
    } catch (e) {
      if (!mounted) return;
      setState(() => _scanning = false);
      _showSnack('Gagal memindai printer: $e', isError: true);
    }
  }

  Future<void> _connectPrinter(CashierPrinter printer) async {
    setState(() => _connectingAddress = printer.address);
    final notifier = ref.read(cashierPrinterProvider.notifier);
    final connected = await notifier.connect(printer);
    if (!mounted) return;
    setState(() => _connectingAddress = '');

    if (connected) {
      _showSnack('✓ Printer berhasil terhubung.');
      await _loadSavedPrinters();
    } else {
      _showSnack('Gagal menghubungkan printer. '
          'Pastikan printer aktif dan siap dipasangkan.', isError: true);
    }
  }

  Future<void> _testPrint() async {
    final notifier = ref.read(cashierPrinterProvider.notifier);
    final ok = await notifier.testPrint();
    if (!mounted) return;
    if (ok) {
      _showSnack('✓ Test print berhasil dikirim ke printer.');
    } else {
      _showSnack('Silakan hubungkan printer terlebih dahulu.', isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError ? Icons.error_rounded : Icons.check_circle_rounded,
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

  @override
  Widget build(BuildContext context) {
    final printerState = ref.watch(cashierPrinterProvider);

    return Scaffold(
      backgroundColor: context.cashierBackground,
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _buildHeader(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: _buildStatusCard(printerState),
          ),
          if (printerState.isConnected) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _buildConnectedCard(printerState),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              'PRINTER',
              style: GoogleFonts.dmSans(
                color: context.cashierMuted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildScanSection(printerState),
          ),
          if (_savedPrinters.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'PRINTER TERSIMPAN',
                style: GoogleFonts.dmSans(
                  color: context.cashierMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            for (final printer in _savedPrinters)
              _buildPrinterTile(printer, isSaved: true),
          ],
          if (_foundPrinters.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'DAFTAR PRINTER',
                style: GoogleFonts.dmSans(
                  color: context.cashierMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            for (final printer in _foundPrinters)
              _buildPrinterTile(printer),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusCard(CashierPrinterState state) {
    final (Color color, String label, IconData icon) = switch (state.status) {
      CashierPrinterStatus.connected => (
          const Color(0xFF2E7D32),
          'Terhubung',
          Icons.bluetooth_connected_rounded
        ),
      CashierPrinterStatus.connecting => (
          const Color(0xFFF9A825),
          'Sedang Menghubungkan',
          Icons.bluetooth_searching_rounded
        ),
      CashierPrinterStatus.disconnected => (
          Colors.red[400]!,
          'Belum Terhubung',
          Icons.bluetooth_disabled_rounded
        ),
    };

    return Container(
      padding: const EdgeInsets.all(20),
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
          Text(
            'Status Printer',
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: context.cashierMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration:
                            BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: GoogleFonts.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.cashierText,
                        ),
                      ),
                    ],
                  ),
                  if (state.printer != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      state.printer!.name,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: context.cashierMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (state.message != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 14, color: Colors.red[400]),
                  const SizedBox(width: 6),
                  Text(
                    state.message!,
                    style: GoogleFonts.dmSans(
                        fontSize: 12, color: Colors.red[700]),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConnectedCard(CashierPrinterState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cashierCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E7D32).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.print_rounded,
                  size: 18, color: const Color(0xFF2E7D32)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Printer: ${state.printer?.name ?? '-'}',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.cashierText,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4A04A).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'DEFAULT',
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFB8860B),
                  ),
                ),
              ),
            ],
          ),
          if (state.printer != null) ...[
            const SizedBox(height: 4),
            Text(
              'MAC: ${state.printer!.address}',
              style: GoogleFonts.dmSans(
                  fontSize: 11, color: context.cashierMuted),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _testPrint,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                      ),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.print_rounded,
                            color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text('Test Print',
                            style: GoogleFonts.dmSans(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      ref.read(cashierPrinterProvider.notifier).disconnect(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.link_off_rounded,
                            color: Colors.red[600], size: 16),
                        const SizedBox(width: 6),
                        Text('Putuskan Koneksi',
                            style: GoogleFonts.dmSans(
                                color: Colors.red[600],
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScanSection(CashierPrinterState state) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hubungkan Printer Bluetooth',
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.cashierText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pindai printer di sekitar untuk dihubungkan.',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: context.cashierMuted,
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _scanning ? null : _scanForPrinters,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                ),
                borderRadius: BorderRadius.circular(50),
              ),
              child: _scanning
                  ? const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.bluetooth_searching_rounded,
                            color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Cari Printer',
                          style: GoogleFonts.dmSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrinterTile(CashierPrinter printer, {bool isSaved = false}) {
    final isConnecting = _connectingAddress == printer.address;
    final isCurrent = ref
        .watch(cashierPrinterProvider)
        .printer
        ?.address == printer.address;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cashierCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.cashierText.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.print_rounded,
                size: 20, color: context.cashierText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  printer.name,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.cashierText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'MAC: ${printer.address}',
                  style:
                      GoogleFonts.dmSans(fontSize: 11, color: context.cashierMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isCurrent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Terhubung',
                  style: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2E7D32))),
            )
          else if (isConnecting)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            GestureDetector(
              onTap: () => _connectPrinter(printer),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4A04A),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Hubungkan',
                    style: GoogleFonts.dmSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF3E2723))),
              ),
            ),
        ],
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
      child: Row(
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
            child: const Icon(Icons.print_rounded,
                color: Color(0xFFD4A04A), size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pengaturan Printer',
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Kelola printer Bluetooth kasir',
                style: GoogleFonts.dmSans(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
