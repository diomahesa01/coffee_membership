import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/kasir_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/kasir_error_message.dart';

class KasirTransaksiScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> memberData;

  const KasirTransaksiScreen({super.key, required this.memberData});

  @override
  ConsumerState<KasirTransaksiScreen> createState() => _KasirTransaksiScreenState();
}

class _ProdukEntry {
  final TextEditingController namaController;
  final TextEditingController hargaController;
  final TextEditingController qtyController;
  _ProdukEntry()
      : namaController = TextEditingController(),
        hargaController = TextEditingController(),
        qtyController = TextEditingController() {
    qtyController.text = '1';
  }

  void dispose() {
    namaController.dispose();
    hargaController.dispose();
    qtyController.dispose();
  }

  int get harga => int.tryParse(hargaController.text.replaceAll('.', '')) ?? 0;
  int get qty => int.tryParse(qtyController.text) ?? 1;
  int get subtotal => harga * qty;
}

class _KasirTransaksiScreenState extends ConsumerState<KasirTransaksiScreen> {
  final List<_ProdukEntry> _produkList = [_ProdukEntry()];
  final TextEditingController _keteranganController = TextEditingController();

  String _paymentMethod = '';
  bool _isLoading = false;
  String _errorMessage = '';

  static const List<Map<String, dynamic>> _paymentMethods = [
    {'id': 'cash', 'label': 'Cash', 'icon': Icons.money_rounded},
    {'id': 'qris', 'label': 'QRIS', 'icon': Icons.qr_code_rounded},
    {'id': 'debit', 'label': 'Debit', 'icon': Icons.credit_card_rounded},
    {'id': 'credit', 'label': 'Credit', 'icon': Icons.credit_score_rounded},
    {'id': 'ewallet', 'label': 'E-Wallet', 'icon': Icons.wallet_rounded},
  ];

  String _formatRupiah(int angka) => Formatters.currency(angka);

  int get _subtotal => _produkList.fold(0, (sum, e) => sum + e.subtotal);
  int get _grandTotal => _subtotal;

  @override
  void dispose() {
    for (final p in _produkList) {
      p.dispose();
    }
    _keteranganController.dispose();
    super.dispose();
  }

  void _tambahProduk() {
    setState(() => _produkList.add(_ProdukEntry()));
  }

  void _hapusProduk(int index) {
    if (_produkList.length <= 1) return;
    setState(() {
      _produkList[index].dispose();
      _produkList.removeAt(index);
    });
  }

  Future<void> _prosesTransaksi() async {
    if (_paymentMethod.isEmpty) {
      setState(() => _errorMessage = 'Pilih metode pembayaran!');
      return;
    }

    final produkData = _produkList
        .where((p) => p.namaController.text.trim().isNotEmpty && p.harga > 0)
        .map((p) => {
              'nama': p.namaController.text.trim(),
              'harga': p.harga,
              'qty': p.qty,
              'subtotal': p.subtotal,
            })
        .toList();

    if (produkData.isEmpty) {
      setState(() => _errorMessage = 'Tambahkan minimal 1 produk!');
      return;
    }

    if (_subtotal < 10000) {
      setState(() => _errorMessage = 'Minimal transaksi Rp 10.000');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final hasil = await ref.read(kasirServiceProvider).prosesTransaksi(
        memberUid: widget.memberData['uid'],
        produk: produkData,
        subtotal: _subtotal,
        grandTotal: _grandTotal,
        paymentMethod: _paymentMethod,
        keterangan: _keteranganController.text.trim(),
      );

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B3827).withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF1B3827), size: 44),
              ),
              const SizedBox(height: 16),
              Text('Transaksi Berhasil!',
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A0A00))),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B3827), Color(0xFF254D38)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.receipt_long_rounded,
                        color: Colors.amber, size: 32),
                    const SizedBox(height: 8),
                    Text(hasil['invoice'] ?? '-',
                        style: GoogleFonts.playfairDisplay(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700)),
                    Text(_formatRupiah(_grandTotal),
                        style: GoogleFonts.dmSans(
                            color: Colors.white60, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _infoRow('Total', _formatRupiah(_grandTotal)),
              _infoRow('Bayar', _paymentMethod.toUpperCase()),
              if (hasil['poinDapat'] != null) ...[
                _infoRow('Poin', '+${hasil['poinDapat']}'),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B3827),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50)),
                  ),
                  child: Text('Selesai',
                      style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Transaksi gagal, coba lagi');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 13)),
          Text(value,
              style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: const Color(0xFF1A0A00))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.memberData;
    final nama = member['nama'] ?? 'Member';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B3827),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Input Transaksi',
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700, fontSize: 18)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info member
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B3827), Color(0xFF254D38)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xFF1B3827).withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10))
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC8854A),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        nama.isNotEmpty ? nama[0].toUpperCase() : 'M',
                        style: GoogleFonts.playfairDisplay(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nama,
                            style: GoogleFonts.playfairDisplay(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16)),
                        const SizedBox(height: 2),
                        Text(
                          '${member['poin'] ?? 0} poin • ${member['level'] ?? 'Bronze'}',
                          style: GoogleFonts.dmSans(
                              color: Colors.white60, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Produk list
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Produk',
                    style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: const Color(0xFF1A0A00))),
                TextButton.icon(
                  onPressed: _tambahProduk,
                  icon: const Icon(Icons.add_circle_rounded, size: 18),
                  label: Text('Tambah',
                      style: GoogleFonts.dmSans(fontWeight: FontWeight.w600)),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF1B3827)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            ...List.generate(_produkList.length, (i) {
              final p = _produkList[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text('Item ${i + 1}',
                            style: GoogleFonts.dmSans(
                                fontSize: 12, color: Colors.grey)),
                        const Spacer(),
                        if (_produkList.length > 1)
                          GestureDetector(
                            onTap: () => _hapusProduk(i),
                            child: Icon(Icons.remove_circle_outline,
                                color: Colors.red.shade400, size: 20),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: p.namaController,
                      style: GoogleFonts.dmSans(
                          color: const Color(0xFF1A0A00), fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Nama produk',
                        hintStyle: GoogleFonts.dmSans(color: Colors.grey),
                        filled: true,
                        fillColor: const Color(0xFFF5F0E6),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: p.hargaController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            style: GoogleFonts.dmSans(
                                color: const Color(0xFF1A0A00), fontSize: 14),
                            decoration: InputDecoration(
                              prefixText: 'Rp ',
                              prefixStyle: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w600),
                              hintText: '0',
                              hintStyle: GoogleFonts.dmSans(color: Colors.grey),
                              filled: true,
                              fillColor: const Color(0xFFF5F0E6),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 1,
                          child: TextField(
                            controller: p.qtyController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            style: GoogleFonts.dmSans(
                                color: const Color(0xFF1A0A00), fontSize: 14),
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              hintText: 'Qty',
                              hintStyle: GoogleFonts.dmSans(color: Colors.grey),
                              filled: true,
                              fillColor: const Color(0xFFF5F0E6),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

            // Total sementara
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Subtotal',
                      style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: const Color(0xFF1A0A00))),
                  Text(_formatRupiah(_subtotal),
                      style: GoogleFonts.playfairDisplay(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: const Color(0xFF1B3827))),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Metode pembayaran
            Text('Metode Pembayaran',
                style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: const Color(0xFF1A0A00))),
            const SizedBox(height: 10),
            ..._paymentMethods.map((pm) {
              final selected = _paymentMethod == pm['id'];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _paymentMethod = pm['id']),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF1B3827)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: selected
                          ? null
                          : Border.all(
                              color: Colors.grey.shade200, width: 1),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          pm['icon'],
                          color: selected ? Colors.white : const Color(0xFF1B3827),
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          pm['label'],
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: selected
                                ? Colors.white
                                : const Color(0xFF1A0A00),
                          ),
                        ),
                        const Spacer(),
                        if (selected)
                          const Icon(Icons.check_circle_rounded,
                              color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                ),
              );
            }),

            if (_errorMessage.isNotEmpty) ...[
              const SizedBox(height: 14),
              KasirErrorMessage(message: _errorMessage),
            ],

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _prosesTransaksi,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B3827),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                    : Text('Proses Transaksi',
                        style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
