import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../providers/kasir_provider.dart';
import '../../widgets/kasir_header.dart';
import '../../widgets/kasir_error_message.dart';
import 'kasir_transaksi_screen.dart';

class KasirCariMemberScreen extends ConsumerStatefulWidget {
  const KasirCariMemberScreen({super.key});

  @override
  ConsumerState<KasirCariMemberScreen> createState() =>
      _KasirCariMemberScreenState();
}

class _KasirCariMemberScreenState extends ConsumerState<KasirCariMemberScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _isScanning = false;
  bool _isLoading = false;
  String _errorMessage = '';
  MobileScannerController? _scannerController;

  @override
  void dispose() {
    _searchController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _cariMember(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final data = await ref.read(kasirServiceProvider).cariMember(query.trim());
      if (!mounted) return;
      if (data != null) {
        _bukaTransaksi(data);
      } else {
        setState(() => _errorMessage = 'Member tidak ditemukan');
      }
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Terjadi kesalahan, coba lagi');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _cariMemberByQR(String qrValue) async {
    // Format QR: "COFFEE_MEMBER:{uid}:{kodeReferral}"
    setState(() {
      _isScanning = false;
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      String uid = qrValue;
      if (qrValue.startsWith('COFFEE_MEMBER:')) {
        final parts = qrValue.split(':');
        if (parts.length >= 2) uid = parts[1];
      }

      final data = await ref.read(kasirServiceProvider).cariMemberByUid(uid);
      if (!mounted) return;
      if (data != null) {
        _bukaTransaksi(data);
      } else {
        setState(() =>
            _errorMessage = 'QR tidak valid atau bukan akun member');
      }
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Terjadi kesalahan, coba lagi');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _bukaTransaksi(Map<String, dynamic> memberData) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            KasirTransaksiScreen(memberData: memberData),
      ),
    );
  }

  void _toggleScanner() {
    setState(() {
      _isScanning = !_isScanning;
      if (_isScanning) {
        _scannerController = MobileScannerController();
      } else {
        _scannerController?.dispose();
        _scannerController = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E6),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                KasirHeader(
                  title: 'Cari Member',
                  subtitle: 'Scan QR atau cari via email / No HP',
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: GoogleFonts.dmSans(
                          color: const Color(0xFF1A0A00)),
                      onSubmitted: _cariMember,
                      decoration: InputDecoration(
                        hintText: 'Email / No HP / Kode Referral',
                        hintStyle: GoogleFonts.dmSans(
                            color: Colors.grey, fontSize: 14),
                        prefixIcon: const Icon(Icons.search_rounded,
                            color: Color(0xFF1B3827)),
                        suffixIcon: _isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF1B3827),
                                  ),
                                ),
                              )
                            : IconButton(
                                icon: const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Color(0xFF1B3827)),
                                onPressed: () =>
                                    _cariMember(_searchController.text),
                              ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [

                      if (_errorMessage.isNotEmpty) ...[
                        KasirErrorMessage(message: _errorMessage),
                        const SizedBox(height: 16),
                      ],

                      // Tombol scan QR
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _toggleScanner,
                          icon: Icon(
                            _isScanning
                                ? Icons.close_rounded
                                : Icons.qr_code_scanner_rounded,
                          ),
                          label: Text(
                            _isScanning ? 'Tutup Scanner' : 'Scan QR Card Member',
                            style: GoogleFonts.dmSans(
                                fontWeight: FontWeight.w600),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF1B3827),
                            side: const BorderSide(
                                color: Color(0xFF1B3827), width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50)),
                          ),
                        ),
                      ),

                      // QR Scanner
                      if (_isScanning) ...[
                        const SizedBox(height: 20),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: SizedBox(
                            height: 280,
                            child: MobileScanner(
                              controller: _scannerController!,
                              onDetect: (capture) {
                                final barcode =
                                    capture.barcodes.firstOrNull;
                                if (barcode?.rawValue != null) {
                                  _scannerController?.stop();
                                  _cariMemberByQR(barcode!.rawValue!);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Arahkan kamera ke QR Card member',
                          style: GoogleFonts.dmSans(
                              color: Colors.grey, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ],

                      const SizedBox(height: 30),

                      // Panduan
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black
                                    .withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Cara Cari Member',
                                style: GoogleFonts.playfairDisplay(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: const Color(0xFF1A0A00))),
                            const SizedBox(height: 14),
                            _panduanItem('1', Icons.qr_code_scanner_rounded,
                                'Scan QR Card',
                                'Minta member tunjukkan QR Card di aplikasinya'),
                            const SizedBox(height: 12),
                            _panduanItem('2', Icons.email_outlined,
                                'Cari via Email',
                                'Ketik email yang didaftarkan member'),
                            const SizedBox(height: 12),
                            _panduanItem('3', Icons.phone_outlined,
                                'Cari via No HP',
                                'Ketik nomor HP yang terdaftar'),
                            const SizedBox(height: 12),
                            _panduanItem('4', Icons.key_outlined,
                                'Cari via Kode Referral',
                                'Ketik kode referral 8 karakter milik member'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _panduanItem(
      String nomor, IconData icon, String judul, String deskripsi) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFF1B3827).withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(nomor,
                style: GoogleFonts.dmSans(
                    color: const Color(0xFF1B3827),
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(judul,
                  style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: const Color(0xFF1A0A00))),
              const SizedBox(height: 2),
              Text(deskripsi,
                  style: GoogleFonts.dmSans(
                      color: Colors.grey, fontSize: 12, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}