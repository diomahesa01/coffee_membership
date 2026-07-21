import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/user_provider.dart';

// ─── Token Warna Premium (Menyesuaikan Tema Aplikasi) ──────
const Color _bgLight = Color(0xFFFFFFFF);
const Color _primaryDark = Color(0xFF04383F); 
const Color _accent = Color(0xFFC9967A);      
const Color _textMuted = Color(0xFF8E8E93);    
const Color _fieldBg = Color(0xFFF2F2F7);

class TopUpScreen extends ConsumerStatefulWidget {
  const TopUpScreen({super.key});

  @override
  ConsumerState<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends ConsumerState<TopUpScreen> {
  final TextEditingController _amountController = TextEditingController();
  
  int _selectedNominal = 0;
  bool _isLoading = false;

  // Daftar preset nominal cepat
  final List<int> _presetNominals = [
    20000, 50000, 100000, 200000, 500000, 1000000
  ];

  @override
  void initState() {
    super.initState();
    // Jika user mengetik manual, hilangkan seleksi pada kotak nominal cepat
    _amountController.addListener(() {
      final input = int.tryParse(_amountController.text.replaceAll('.', ''));
      if (input != null && !_presetNominals.contains(input)) {
        setState(() => _selectedNominal = 0);
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String _formatRupiah(int angka) {
    final result = angka.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
    return 'Rp $result';
  }

  // ─── ALUR TAHAP 1: Proses Simulasi Top Up ─────────────────────────────────
  Future<void> _prosesTopUp(String metodePembayaran, int nominal) async {
    setState(() => _isLoading = true);

    try {
      // 1. Panggil fungsi topUpSaldo dari UserService
      await ref.read(userServiceProvider).topUpSaldo(nominal);
      
      if (!mounted) return;

      // 2. Tutup Bottom Sheet Pemilihan Pembayaran
      Navigator.pop(context);

      // 3. Tampilkan Dialog Sukses
      await showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Column(
            children: [
              Icon(Icons.check_circle_rounded, color: Color(0xFF34C759), size: 48),
              SizedBox(height: 8),
              Text('Top Up Berhasil!'),
            ],
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Saldo sebesar ${_formatRupiah(nominal)} melalui $metodePembayaran telah ditambahkan ke dompet kamu.',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () {
                Navigator.pop(ctx); // Tutup dialog
                Navigator.pop(context); // Kembali ke Dashboard
              },
              child: Text('Selesai', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: _primaryDark)),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal melakukan top up: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  // ─── BOTTOM SHEET: Pilih Metode Pembayaran (Simulasi) ─────────────────────
  void _showPaymentMethodSheet(int nominalTopUp) {
    String selectedMethod = 'BCA Virtual Account';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(ctx).padding.bottom + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: _textMuted.withOpacity(0.3), borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 20),
                  Text('Konfirmasi Top Up', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: _primaryDark)),
                  const SizedBox(height: 16),
                  
                  // Rincian
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: _fieldBg, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Nominal', style: GoogleFonts.poppins(color: _textMuted)),
                        Text(_formatRupiah(nominalTopUp), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: _primaryDark, fontSize: 16)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text('Pilih Metode Pembayaran', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: _primaryDark)),
                  const SizedBox(height: 12),

                  // Pilihan Pembayaran
                  _buildPaymentOption('BCA Virtual Account', Icons.account_balance_rounded, selectedMethod, (val) => setModalState(() => selectedMethod = val)),
                  _buildPaymentOption('Mandiri Virtual Account', Icons.account_balance_rounded, selectedMethod, (val) => setModalState(() => selectedMethod = val)),
                  _buildPaymentOption('QRIS', Icons.qr_code_scanner_rounded, selectedMethod, (val) => setModalState(() => selectedMethod = val)),
                  _buildPaymentOption('GoPay', Icons.account_balance_wallet_rounded, selectedMethod, (val) => setModalState(() => selectedMethod = val)),
                  
                  const SizedBox(height: 24),

                  // Tombol Bayar
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      color: _primaryDark,
                      borderRadius: BorderRadius.circular(14),
                      onPressed: _isLoading ? null : () => _prosesTopUp(selectedMethod, nominalTopUp),
                      child: _isLoading 
                        ? const CupertinoActivityIndicator(color: Colors.white)
                        : Text('Bayar Sekarang', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPaymentOption(String title, IconData icon, String selectedValue, Function(String) onSelect) {
    final bool isSelected = title == selectedValue;
    return GestureDetector(
      onTap: () => onSelect(title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? _primaryDark.withOpacity(0.05) : Colors.transparent,
          border: Border.all(color: isSelected ? _primaryDark : _fieldBg, width: 2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? _primaryDark : _textMuted, size: 24),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: GoogleFonts.poppins(fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? _primaryDark : _textMuted))),
            if (isSelected) const Icon(Icons.check_circle_rounded, color: _primaryDark),
          ],
        ),
      ),
    );
  }

  // ─── TAMPILAN HALAMAN UTAMA TOP UP ──────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      appBar: AppBar(
        backgroundColor: _bgLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _primaryDark, size: 20), onPressed: () => Navigator.pop(context)),
        title: Text('Top Up Saldo', style: GoogleFonts.montserrat(color: _primaryDark, fontWeight: FontWeight.w800, fontSize: 18)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mau top up berapa hari ini?', style: GoogleFonts.poppins(fontSize: 14, color: _textMuted)),
                    const SizedBox(height: 24),
                    
                    // Grid Nominal Cepat
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _presetNominals.map((nominal) {
                        final isSelected = _selectedNominal == nominal;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedNominal = nominal;
                              _amountController.text = nominal.toString();
                            });
                          },
                          child: Container(
                            width: (MediaQuery.of(context).size.width - 48 - 12) / 2, // Bagi 2 kolom
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: isSelected ? _primaryDark : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isSelected ? _primaryDark : _fieldBg, width: 2),
                              boxShadow: isSelected ? [BoxShadow(color: _primaryDark.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))] : [],
                            ),
                            child: Center(
                              child: Text(
                                _formatRupiah(nominal),
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isSelected ? Colors.white : _primaryDark,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 32),
                    Text('Atau masukkan nominal lainnya', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: _primaryDark)),
                    const SizedBox(height: 12),

                    // Input Manual
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(color: _fieldBg, borderRadius: BorderRadius.circular(16)),
                      child: TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold, color: _primaryDark),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          prefixText: 'Rp ',
                          prefixStyle: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold, color: _primaryDark),
                          hintText: '0',
                          hintStyle: GoogleFonts.montserrat(color: _textMuted.withOpacity(0.5)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Tombol Lanjutkan (Sticky di bawah)
            Container(
              padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).padding.bottom + 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
              ),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoButton(
                  color: _accent,
                  borderRadius: BorderRadius.circular(16),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  onPressed: () {
                    final int? inputNominal = int.tryParse(_amountController.text.replaceAll('.', ''));
                    if (inputNominal == null || inputNominal < 10000) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Minimal top up adalah Rp 10.000')));
                      return;
                    }
                    // Buka Bottom Sheet Pembayaran
                    _showPaymentMethodSheet(inputNominal);
                  },
                  child: Text('Lanjutkan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}