import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/transaksi_model.dart';
import '../../providers/user_provider.dart';

const Color _primaryDark = Color(0xFF04383F);
const Color _accent = Color(0xFFC9967A);
const Color _textMuted = Color(0xFF8E8E93);
const Color _fieldBg = Color(0xFFF2F2F7);

class RiwayatScreen extends ConsumerStatefulWidget {
  const RiwayatScreen({super.key});

  @override
  ConsumerState<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends ConsumerState<RiwayatScreen> {
  DateTime? _filterStart;
  DateTime? _filterEnd;

  bool get _isFilterActive => _filterStart != null && _filterEnd != null;

  String _formatRupiah(int angka) {
    return 'Rp ${NumberFormat('#,###', 'id_ID').format(angka)}';
  }

  DateTime? _parseTanggal(Map<String, dynamic> data) {
    final raw = data['tanggal'] ?? data['createdAt'];
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    return (raw as dynamic).toDate();
  }

  int _parseNominal(Map<String, dynamic> data) {
    return (data['nominal'] ?? data['totalHarga'] ?? 0) as int;
  }

  List<Map<String, dynamic>> _parseItems(Map<String, dynamic> data) {
    final items = data['items'];
    if (items is! List) return [];
    return items.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  bool _isInRange(DateTime tanggal) {
    if (!_isFilterActive) return true;
    final dateOnly = DateTime(tanggal.year, tanggal.month, tanggal.day);
    return !dateOnly.isBefore(_filterStart!) && !dateOnly.isAfter(_filterEnd!);
  }

  Future<void> _pilihRentangTanggal() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now.add(const Duration(days: 1)),
      initialDateRange: _isFilterActive
          ? DateTimeRange(start: _filterStart!, end: _filterEnd!)
          : DateTimeRange(
              start: now.subtract(const Duration(days: 30)),
              end: now,
            ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: _primaryDark,
                  onPrimary: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _filterStart = picked.start;
        _filterEnd = picked.end;
      });
    }
  }

  void _resetFilter() {
    setState(() {
      _filterStart = null;
      _filterEnd = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.read(userServiceProvider).getCurrentUid();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            'Riwayat',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: _primaryDark,
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: _primaryDark,
          actions: [
            GestureDetector(
              onTap: _isFilterActive ? _pilihRentangTanggal : _pilihRentangTanggal,
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _isFilterActive
                      ? _primaryDark.withOpacity(0.1)
                      : _fieldBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _isFilterActive
                      ? Icons.filter_alt_rounded
                      : Icons.filter_alt_outlined,
                  color: _isFilterActive ? _primaryDark : _textMuted,
                  size: 20,
                ),
              ),
            ),
          ],
          bottom: TabBar(
            indicatorColor: _primaryDark,
            labelColor: _primaryDark,
            unselectedLabelColor: _textMuted,
            labelStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            unselectedLabelStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            indicatorWeight: 3,
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 24),
            tabs: const [
              Tab(text: 'E-Wallet'),
              Tab(text: 'Pesanan'),
            ],
          ),
        ),
        body: Column(
          children: [
            if (_isFilterActive) _buildFilterBanner(),
            Expanded(
              child: TabBarView(
                children: [
                  _buildTabEWallet(uid),
                  _buildTabPesanan(uid),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBanner() {
    final fmt = DateFormat('dd MMM yyyy');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      color: _primaryDark.withOpacity(0.05),
      child: Row(
        children: [
          Icon(Icons.date_range_rounded, size: 16, color: _primaryDark),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${fmt.format(_filterStart!)} - ${fmt.format(_filterEnd!)}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _primaryDark,
              ),
            ),
          ),
          GestureDetector(
            onTap: _resetFilter,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _primaryDark.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Reset',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _primaryDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabPesanan(String uid) {
    return StreamBuilder<List<TransaksiModel>>(
      stream: ref.read(userServiceProvider).getRiwayatPesananMenu(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: _primaryDark),
          );
        }

        final semua = snapshot.data ?? [];
        final riwayat = semua.where((t) => _isInRange(t.tanggal)).toList();

        if (semua.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: _textMuted.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada pesanan',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _primaryDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pesanan dari "Pesan Sekarang" akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: _textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (riwayat.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 64,
                    color: _textMuted.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tidak ada pesanan',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _primaryDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tidak ada pesanan pada rentang tanggal yang dipilih.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: _textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: riwayat.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (ctx, i) {
            final model = riwayat[i];
            return _buildOrderCard({
              'tipe': model.tipe,
              'nominal': model.nominal,
              'status': model.status,
              'tanggal': model.tanggal,
              'items': (model as dynamic).items ?? [],
              'keterangan': (model as dynamic).keterangan ?? 'Pesanan Menu',
              'poinDapat': (model as dynamic).poin ?? 0,
              'tipePesanan': (model as dynamic).tipePesanan ?? 'Dine In / Takeaway',
            });
          },
        );
      },
    );
  }

  Widget _buildTabEWallet(String uid) {
    return StreamBuilder<List<TransaksiModel>>(
      stream: ref.read(userServiceProvider).getRiwayatTransaksi(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: _primaryDark),
          );
        }

        final semua = (snapshot.data ?? [])
            .where((t) => t.tipe == 'Top Up')
            .toList();
        final list = semua.where((t) => _isInRange(t.tanggal)).toList();

        if (semua.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 64,
                    color: _textMuted.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada transaksi',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _primaryDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Riwayat Top Up dan mutasi saldo akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: _textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (list.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 64,
                    color: _textMuted.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tidak ada transaksi',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _primaryDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tidak ada transaksi pada rentang tanggal yang dipilih.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: _textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final t = list[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _fieldBg),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _primaryDark.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: _primaryDark,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.tipe,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: _primaryDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('dd MMM yyyy, HH:mm').format(t.tanggal),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    '+ ${_formatRupiah(t.nominal)}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.green,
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

  Widget _buildOrderCard(Map<String, dynamic> data) {
    final tanggal = _parseTanggal(data);
    final nominal = _parseNominal(data);
    final keterangan = data['keterangan'] ?? 'Pembelian Produk';
    final tipePesanan = data['tipePesanan'] as String?;
    final status = data['status'] as String? ?? 'Selesai';
    final poinDapat = data['poinDapat'] ?? data['poin'] ?? 0;
    final items = _parseItems(data);
    final sumber = data['sumber'] as String?;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _fieldBg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: CircleAvatar(
            backgroundColor: _primaryDark.withOpacity(0.1),
            child: Icon(
              sumber == 'app'
                  ? Icons.local_cafe_rounded
                  : Icons.receipt_long_rounded,
              color: _primaryDark,
              size: 20,
            ),
          ),
          title: Text(
            keterangan,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: _primaryDark,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              tanggal != null
                  ? DateFormat('dd MMM yyyy, HH:mm').format(tanggal)
                  : 'Tanggal tidak diketahui',
              style: GoogleFonts.poppins(fontSize: 11, color: _textMuted),
            ),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatRupiah(nominal),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: _accent,
                ),
              ),
              const SizedBox(height: 2),
              _buildStatusChip(status),
            ],
          ),
          children: [
            if (tipePesanan != null) ...[
              _buildDetailRow('Tipe Pesanan', tipePesanan),
              const SizedBox(height: 8),
            ],
            if (items.isNotEmpty) ...[
              Text(
                'Detail Item',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _primaryDark,
                ),
              ),
              const SizedBox(height: 6),
              ...items.map((item) {
                final qty = item['qty'] ?? 1;
                final nama = item['nama'] ?? item['name'] ?? 'Item';
                final harga = item['harga'] ?? item['price'] ?? 0;
                final subtotal = (harga as int) * (qty as int);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${qty}x $nama',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: _textMuted,
                          ),
                        ),
                      ),
                      Text(
                        _formatRupiah(subtotal),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _primaryDark,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
            ],
            _buildDetailRow('Poin Diperoleh', '+$poinDapat pts'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 12, color: _textMuted),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _primaryDark,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color bg;
    Color fg;
    switch (status.toLowerCase()) {
      case 'menunggu pembayaran':
        bg = const Color(0xFFFFF3E0);
        fg = const Color(0xFFE65100);
        break;
      case 'success':
      case 'selesai':
      case 'berhasil':
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        break;
      default:
        bg = _fieldBg;
        fg = _textMuted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: GoogleFonts.poppins(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
