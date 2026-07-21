import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/main_nav_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';
import '../../providers/menu_provider.dart';
import '../../models/menu_model.dart';
import 'qris_scanner_screen.dart';

const Color _bgLight = Color(0xFFFFFFFF);
const Color _creamBg = Color(0xFFF2F2F7);
const Color _cardBg = Color(0xFFFFFFFF);
const Color _fieldBg = Color(0xFFF2F2F7);
const Color _primaryDark = Color(0xFF04383F);
const Color _accent = Color(0xFFC9967A);
const Color _textMuted = Color(0xFF8E8E93);

class TransaksiScreen extends ConsumerStatefulWidget {
  const TransaksiScreen({super.key});

  @override
  ConsumerState<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends ConsumerState<TransaksiScreen> {
  final Map<MenuModel, int> _cart = {};

  String _tipePesanan = 'Dine-in';
  String _metodePembayaran = 'Tunai';
  String _selectedCategory = 'Semua';
  bool _isLoading = false;
  List<MenuModel> _menuList = [];
  StreamSubscription? _menuSub;
  List<String> get _categories {
    final set = <String>{'Semua'};
    for (final item in _menuList) {
      set.add(item.kategori);
    }
    return set.toList();
  }

  int get totalItemCount => _cart.values.fold(0, (sum, qty) => sum + qty);
  int get totalHarga => _cart.entries.fold(0, (sum, e) => sum + (e.key.harga * e.value));
  int get totalPoin => (totalHarga / 10000).floor() * 10;

  List<MenuModel> get _filteredMenu {
    if (_selectedCategory == 'Semua') return _menuList;
    return _menuList.where((item) => item.kategori == _selectedCategory).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadMenus();
  }

  void _loadMenus() {
    _menuSub = ref.read(menuServiceProvider).getMenus().listen((snapshot) {
      if (!mounted) return;
      final menus = snapshot.docs.map((doc) {
        return MenuModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
      setState(() => _menuList = menus);
    });
  }

  @override
  void dispose() {
    _menuSub?.cancel();
    super.dispose();
  }

  String _formatRupiah(int angka) {
    final result = angka.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
    return 'Rp $result';
  }

  void _handleCheckout() async {
    if (_cart.isEmpty) return;

    // ✅ JIKA QRIS DIPILIH, BUKA KAMERA DULU SEBELUM LOADING
    if (_metodePembayaran == 'QRIS') {
      final scanResult = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const QrisScannerScreen()),
      );

      // Jika user membatalkan (tekan tombol back) tanpa men-scan, hentikan proses
      if (scanResult == null) return;

      print("Hasil scan: $scanResult");
    }

    setState(() => _isLoading = true);

    try {
      final itemsData = _cart.entries.map((e) => {
        'nama': e.key.nama,
        'qty': e.value,
        'harga': e.key.harga,
      }).toList();

      await ref.read(userServiceProvider).processOrder(
        items: itemsData,
        totalHarga: totalHarga,
        totalPoin: totalPoin,
        tipePesanan: _tipePesanan,
        metodePembayaran: _metodePembayaran,
      );

      if (!mounted) return;

      final receiptItems = _cart.entries.map((e) => {
        'name': e.key.nama,
        'qty': e.value,
        'subtotal': e.key.harga * e.value,
      }).toList();
      
      final int finalTotal = totalHarga;
      final int finalPoin = totalPoin;
      final String finalTipe = _tipePesanan;
      final String finalMetode = _metodePembayaran;

      setState(() => _cart.clear());

      _showReceiptDialog(
        items: receiptItems,
        total: finalTotal,
        poin: finalPoin,
        tipePesanan: finalTipe,
        metodePembayaran: finalMetode,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memproses pesanan: $e', style: GoogleFonts.poppins(color: Colors.white))),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showReceiptDialog({
    required List<Map<String, dynamic>> items,
    required int total,
    required int poin,
    required String tipePesanan,
    required String metodePembayaran,
  }) {
    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CupertinoAlertDialog(
        title: Column(
          children: [
            const Icon(Icons.check_circle_rounded, color: Color(0xFF34C759), size: 48),
            const SizedBox(height: 8),
            Text('Pesanan Diterima!', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 18, color: _primaryDark)),
          ],
        ),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ Tampilan Instruksi Sesuai Metode Pembayaran
              if (metodePembayaran == 'QRIS') ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFF34C759).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFF34C759)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Scan Berhasil! Saldo dompet digitalmu telah dipotong (Simulasi).',
                          style: GoogleFonts.poppins(fontSize: 11, color: _primaryDark, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ] else ...[
                Text('Tunjukkan layar ini ke kasir untuk melakukan pembayaran tunai.', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 12, color: _textMuted)),
                const SizedBox(height: 14),
              ],

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: _fieldBg, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tipe Pesanan:', style: GoogleFonts.poppins(fontSize: 12, color: _textMuted)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: _primaryDark.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                          child: Text(tipePesanan, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: _primaryDark)),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    ...items.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text('${item['qty']}x ${item['name']}', style: GoogleFonts.poppins(fontSize: 12, color: _primaryDark, fontWeight: FontWeight.w500))),
                              Text(_formatRupiah(item['subtotal'] as int), style: GoogleFonts.poppins(fontSize: 12, color: _primaryDark, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total:', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: _primaryDark)),
                        Text(_formatRupiah(total), style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w800, color: _accent)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Poin Diperoleh:', style: GoogleFonts.poppins(fontSize: 11, color: _textMuted)),
                        Text('+$poin pts', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF34C759))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(ctx);
              MainNavController.goToTab(MainNavController.riwayatTabIndex);
              Navigator.pop(context);
            },
            child: Text('Lihat Riwayat', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: _primaryDark)),
          ),
        ],
      ),
    );
  }

  void _showCheckoutBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
              padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(ctx).padding.bottom + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: _textMuted.withOpacity(0.3), borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 16),
                  Text('Ringkasan Pesanan', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: _primaryDark)),
                  const SizedBox(height: 16),

                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.30),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _cart.length,
                      separatorBuilder: (_, __) => const Divider(height: 16),
                      itemBuilder: (context, index) {
                        final item = _cart.keys.elementAt(index);
                        final qty = _cart[item]!;
                        return Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: item.gambarUrl.isNotEmpty
                                  ? Image.network(item.gambarUrl, width: 36, height: 36, fit: BoxFit.cover)
                                  : Container(
                                      width: 36, height: 36,
                                      decoration: BoxDecoration(color: _fieldBg, borderRadius: BorderRadius.circular(10)),
                                      child: const Icon(Icons.coffee_rounded, color: _primaryDark, size: 20),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.nama, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: _primaryDark)),
                                  Text('${_formatRupiah(item.harga)} x $qty', style: GoogleFonts.poppins(color: _textMuted, fontSize: 11)),
                                ],
                              ),
                            ),
                            Text(_formatRupiah(item.harga * qty), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: _primaryDark)),
                          ],
                        );
                      },
                    ),
                  ),
                  const Divider(height: 24),

                  Text('Metode Pembayaran', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: _primaryDark)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setModalState(() => _metodePembayaran = 'QRIS');
                            setState(() => _metodePembayaran = 'QRIS');
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: _metodePembayaran == 'QRIS' ? _primaryDark : _fieldBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _metodePembayaran == 'QRIS' ? _primaryDark : Colors.transparent),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.qr_code_scanner_rounded, size: 18, color: _metodePembayaran == 'QRIS' ? Colors.white : _textMuted),
                                const SizedBox(width: 6),
                                Text('Scan QRIS', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: _metodePembayaran == 'QRIS' ? Colors.white : _textMuted)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setModalState(() => _metodePembayaran = 'Tunai');
                            setState(() => _metodePembayaran = 'Tunai');
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: _metodePembayaran == 'Tunai' ? _primaryDark : _fieldBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _metodePembayaran == 'Tunai' ? _primaryDark : Colors.transparent),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.payments_rounded, size: 18, color: _metodePembayaran == 'Tunai' ? Colors.white : _textMuted),
                                const SizedBox(width: 6),
                                Text('Tunai', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: _metodePembayaran == 'Tunai' ? Colors.white : _textMuted)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Poin yang didapat', style: GoogleFonts.poppins(fontSize: 13, color: _textMuted)),
                      Text('+$totalPoin pts', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: _accent)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Bayar', style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: _primaryDark)),
                      Text(_formatRupiah(totalHarga), style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w800, color: _primaryDark)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      color: _primaryDark,
                      borderRadius: BorderRadius.circular(14),
                      onPressed: _isLoading
                          ? null
                          : () {
                              Navigator.pop(ctx); // Tutup modal dulu biar UX rapi
                              _handleCheckout(); // Jalankan logika (buka kamera dll)
                            },
                      child: Text('Konfirmasi & Buat Pesanan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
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

  // --- SISA WIDGET BUILD SEPERTI BIASA ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      appBar: AppBar(
        backgroundColor: _bgLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _primaryDark, size: 20), onPressed: () => Navigator.pop(context)),
        title: Text('Pesan Menu ☕', style: GoogleFonts.montserrat(color: _primaryDark, fontWeight: FontWeight.w800, fontSize: 18)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: _creamBg, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    _buildTipeButton('Dine-in', Icons.restaurant_rounded),
                    _buildTipeButton('Takeaway', Icons.shopping_bag_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: isSelected ? _primaryDark : _creamBg, borderRadius: BorderRadius.circular(20)),
                      child: Text(cat, style: GoogleFonts.poppins(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? Colors.white : _textMuted)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                physics: const BouncingScrollPhysics(),
                itemCount: _filteredMenu.length,
                itemBuilder: (context, i) {
                  final item = _filteredMenu[i];
                  final qty = _cart[item] ?? 0;
                  return _buildMenuItemCard(item, qty);
                },
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _cart.isEmpty
          ? null
          : Container(
              color: Colors.transparent,
              padding: EdgeInsets.fromLTRB(20, 10, 20, MediaQuery.of(context).padding.bottom + 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: _primaryDark,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: _primaryDark.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 8))],
                ),
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('$totalItemCount Item', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                            const SizedBox(width: 6),
                            Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.white38, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text('+$totalPoin pts', style: GoogleFonts.poppins(color: _accent, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Text(_formatRupiah(totalHarga), style: GoogleFonts.montserrat(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const Spacer(),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      color: _accent,
                      borderRadius: BorderRadius.circular(12),
                      minSize: 0,
                      onPressed: _showCheckoutBottomSheet,
                      child: Row(
                        children: [
                          Text('Lanjut', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTipeButton(String title, IconData icon) {
    final bool isSelected = _tipePesanan == title;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tipePesanan = title),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: isSelected ? _cardBg : Colors.transparent, borderRadius: BorderRadius.circular(10), boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))] : null),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? _primaryDark : _textMuted),
              const SizedBox(width: 6),
              Text(title, style: GoogleFonts.poppins(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? _primaryDark : _textMuted)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItemCard(MenuModel item, int qty) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _cardBg, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: item.gambarUrl.isNotEmpty
                ? Image.network(item.gambarUrl, width: 56, height: 56, fit: BoxFit.cover)
                : Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(color: _creamBg, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.coffee_rounded, color: _primaryDark, size: 26),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nama, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: _primaryDark)),
                Text(item.keterangan, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.poppins(color: _textMuted, fontSize: 11)),
                const SizedBox(height: 6),
                Text(_formatRupiah(item.harga), style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13, color: _accent)),
              ],
            ),
          ),
          Row(
            children: [
              if (qty > 0) ...[
                GestureDetector(
                  onTap: () => setState(() { if (qty > 1) { _cart[item] = qty - 1; } else { _cart.remove(item); } }),
                  child: Container(width: 28, height: 28, decoration: const BoxDecoration(color: _fieldBg, shape: BoxShape.circle), child: const Icon(Icons.remove_rounded, size: 16, color: _primaryDark)),
                ),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('$qty', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: _primaryDark))),
              ],
              GestureDetector(
                onTap: () => setState(() => _cart[item] = qty + 1),
                child: Container(width: 28, height: 28, decoration: const BoxDecoration(color: _primaryDark, shape: BoxShape.circle), child: const Icon(Icons.add_rounded, size: 16, color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── HALAMAN KAMERA SCANNER (Ditaruh di file yang sama agar rapi) ───────────
class QrisScannerScreen extends StatefulWidget {
  const QrisScannerScreen({super.key});

  @override
  State<QrisScannerScreen> createState() => _QrisScannerScreenState();
}

class _QrisScannerScreenState extends State<QrisScannerScreen> {
  // 1. DEKLARASI VARIABEL (WAJIB ADA)
  final MobileScannerController _controller = MobileScannerController();
  final ImagePicker _picker = ImagePicker();

  // 2. DEFINISI FUNGSI (WAJIB ADA)
  Future<void> _pickFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      // Menganalisis gambar yang dipilih
      final BarcodeCapture? barcode = await _controller.analyzeImage(image.path);
      
      if (barcode != null && barcode.barcodes.isNotEmpty) {
        final String? rawValue = barcode.barcodes.first.rawValue;
        if (rawValue != null && mounted) {
          Navigator.pop(context, rawValue);
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QRIS tidak ditemukan di gambar ini.')),
        );
      }
    }
  }

  // 3. PEMBERSIHAN MEMORI
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // 4. TAMPILAN (BUILD)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QRIS Kasir'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library_rounded),
            onPressed: _pickFromGallery, // Sekarang _pickFromGallery sudah dikenal
          ),
        ],
      ),
      body: MobileScanner(
        controller: _controller, // Sekarang _controller sudah dikenal
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            final String? rawValue = barcodes.first.rawValue;
            if (rawValue != null) {
              Navigator.pop(context, rawValue);
            }
          }
        },
      ),
    );
  }
}