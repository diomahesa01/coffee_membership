import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/reward_model.dart';
import '../../providers/admin_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/error_handler.dart';
import '../../constants/admin_design.dart';

class AdminRewardScreen extends ConsumerStatefulWidget {
  const AdminRewardScreen({super.key});

  @override
  ConsumerState<AdminRewardScreen> createState() => _AdminRewardScreenState();
}

class _AdminRewardScreenState extends ConsumerState<AdminRewardScreen> {
  final _searchController = TextEditingController();

  String _searchQuery = '';
  String _filterStatus = 'Semua';
  String _filterKategori = 'Semua';
  String _sortBy = 'Tanggal Dibuat';
  bool _sortAsc = false;

  final List<String> _statusList = ['Semua', 'Draft', 'Aktif', 'Nonaktif', 'Habis'];
  final List<String> _sortList = [
    'Poin Terendah',
    'Poin Tertinggi',
    'Jumlah Ditukar',
    'Tanggal Dibuat',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Voucher': return Icons.local_offer;
      case 'Produk Gratis': return Icons.coffee;
      case 'Diskon': return Icons.percent;
      case 'Merchandise': return Icons.shopping_bag;
      case 'Benefit Membership': return Icons.stars;
      default: return Icons.card_giftcard;
    }
  }

  Color _warnaKategori(String kategori) {
    switch (kategori) {
      case 'Voucher': return Colors.orange;
      case 'Produk Gratis': return Colors.orange;
      case 'Diskon': return Colors.green;
      case 'Merchandise': return Colors.purple;
      case 'Benefit Membership': return Colors.blue;
      default: return Colors.grey;
    }
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Aktif': return Colors.green;
      case 'Draft': return Colors.grey;
      case 'Nonaktif': return Colors.red;
      case 'Habis': return Colors.orange;
      default: return Colors.grey;
    }
  }

  List<RewardModel> _filterAndSort(List<RewardModel> rewards) {
    var result = rewards.where((r) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!r.nama.toLowerCase().contains(q) &&
            !r.deskripsi.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_filterStatus != 'Semua' && r.status != _filterStatus) return false;
      if (_filterKategori != 'Semua' && r.kategori != _filterKategori) return false;
      return true;
    }).toList();

    result.sort((a, b) {
      int cmp;
      switch (_sortBy) {
        case 'Poin Terendah':
          cmp = a.poinDibutuhkan.compareTo(b.poinDibutuhkan);
          break;
        case 'Poin Tertinggi':
          cmp = b.poinDibutuhkan.compareTo(a.poinDibutuhkan);
          break;
        case 'Jumlah Ditukar':
          cmp = b.jumlahDitukar.compareTo(a.jumlahDitukar);
          break;
        default:
          cmp = (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0));
          break;
      }
      return _sortAsc ? cmp : -cmp;
    });

    return result;
  }

  void _tampilDetail(RewardModel reward) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AdminStyle.cardRadius)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollController) => _buildDetailSheet(reward, scrollController),
      ),
    );
  }

  Widget _buildDetailSheet(RewardModel reward, ScrollController sc) {
    final warnaStatus = _warnaStatus(reward.status);
    final warnaKat = _warnaKategori(reward.kategori);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: ListView(
        controller: sc,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AdminStyle.muted.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: warnaKat.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(_ikonKategori(reward.kategori), color: warnaKat, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(reward.nama, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AdminStyle.darkText)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: warnaStatus.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AdminStyle.cardRadius),
                      ),
                      child: Text(reward.status, style: TextStyle(color: warnaStatus, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _detailField('Deskripsi', reward.deskripsi),
          _detailField('Kategori', reward.kategori),
          _detailField('Poin Dibutuhkan', Formatters.currency(reward.poinDibutuhkan)),
          _detailField('Stock', reward.stock.toString()),
          _detailField('Jumlah Ditukar', reward.jumlahDitukar.toString()),
          if (reward.tanggalMulai != null)
            _detailField('Tanggal Mulai', Formatters.date(reward.tanggalMulai!)),
          if (reward.tanggalSelesai != null)
            _detailField('Tanggal Berakhir', Formatters.date(reward.tanggalSelesai!)),
          if (reward.createdAt != null)
            _detailField('Dibuat', Formatters.date(reward.createdAt!)),
          if (reward.updatedAt != null)
            _detailField('Terakhir Diubah', Formatters.date(reward.updatedAt!)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _tampilEdit(reward);
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminStyle.primary,
                    side: const BorderSide(color: AdminStyle.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _konfirmasiToggle(reward);
                  },
                  icon: Icon(reward.tersedia ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                  label: Text(reward.tersedia ? 'Nonaktifkan' : 'Aktifkan'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: reward.tersedia ? Colors.orange : Colors.green,
                    side: BorderSide(color: reward.tersedia ? Colors.orange : Colors.green),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _konfirmasiHapus(reward);
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Hapus Reward'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 13)),
          ),
          Expanded(child: Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 13))),
        ],
      ),
    );
  }

  void _tampilTambah() {
    final namaC = TextEditingController();
    final deskripsiC = TextEditingController();
    final poinC = TextEditingController();
    final stockC = TextEditingController();
    String kategori = RewardModel.kategoriList.first;
    DateTime? tglMulai;
    DateTime? tglSelesai;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
          title: const Text('Tambah Reward'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaC,
                  decoration: InputDecoration(labelText: 'Nama Reward', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deskripsiC,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: kategori,
                  decoration: InputDecoration(labelText: 'Kategori', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                  items: RewardModel.kategoriList.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                  onChanged: (v) => setDState(() => kategori = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: poinC,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Poin Dibutuhkan',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.stars, color: Colors.amber),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: stockC,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Stock Reward',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.inventory, color: AdminStyle.primary),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _dateField(ctx2, 'Tgl Mulai', tglMulai, (d) => setDState(() => tglMulai = d)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _dateField(ctx2, 'Tgl Berakhir', tglSelesai, (d) => setDState(() => tglSelesai = d)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (namaC.text.isEmpty) {
                  _showError('Nama reward wajib diisi');
                  return;
                }
                final poin = int.tryParse(poinC.text);
                if (poin == null || poin <= 0) {
                  _showError('Poin harus berupa angka > 0');
                  return;
                }
                final stock = int.tryParse(stockC.text) ?? 0;
                if (stock < 0) {
                  _showError('Stock tidak boleh negatif');
                  return;
                }
                if (tglMulai != null && tglSelesai != null && tglSelesai!.isBefore(tglMulai!)) {
                  _showError('Tanggal berakhir harus setelah tanggal mulai');
                  return;
                }
                try {
                  await ref.read(adminServiceProvider).tambahReward(
                    nama: namaC.text,
                    deskripsi: deskripsiC.text,
                    poinDibutuhkan: poin,
                    kategori: kategori,
                    stock: stock,
                    tanggalMulai: tglMulai,
                    tanggalSelesai: tglSelesai,
                  );
                  if (!mounted) return;
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reward berhasil ditambahkan'), backgroundColor: Colors.green));
                } catch (e) {
                  _showError(FirebaseExceptionHandler.handle(e));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AdminStyle.primary, foregroundColor: Colors.white),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _tampilEdit(RewardModel reward) {
    final namaC = TextEditingController(text: reward.nama);
    final deskripsiC = TextEditingController(text: reward.deskripsi);
    final poinC = TextEditingController(text: reward.poinDibutuhkan.toString());
    final stockC = TextEditingController(text: reward.stock.toString());
    String kategori = reward.kategori;
    bool tersedia = reward.tersedia;
    DateTime? tglMulai = reward.tanggalMulai;
    DateTime? tglSelesai = reward.tanggalSelesai;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
          title: const Text('Edit Reward'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaC,
                  decoration: InputDecoration(labelText: 'Nama Reward', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deskripsiC,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: kategori,
                  decoration: InputDecoration(labelText: 'Kategori', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                  items: RewardModel.kategoriList.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                  onChanged: (v) => setDState(() => kategori = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: poinC,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Poin Dibutuhkan',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.stars, color: Colors.amber),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: stockC,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Stock Reward',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.inventory, color: AdminStyle.primary),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _dateField(ctx2, 'Tgl Mulai', tglMulai, (d) => setDState(() => tglMulai = d)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _dateField(ctx2, 'Tgl Berakhir', tglSelesai, (d) => setDState(() => tglSelesai = d)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  title: const Text('Tersedia / Aktif', style: TextStyle(fontSize: 14)),
                  value: tersedia,
                  activeColor: AdminStyle.primary,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => setDState(() => tersedia = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (namaC.text.isEmpty) {
                  _showError('Nama reward wajib diisi');
                  return;
                }
                final poin = int.tryParse(poinC.text);
                if (poin == null || poin <= 0) {
                  _showError('Poin harus berupa angka > 0');
                  return;
                }
                final stock = int.tryParse(stockC.text) ?? 0;
                if (stock < 0) {
                  _showError('Stock tidak boleh negatif');
                  return;
                }
                if (tglMulai != null && tglSelesai != null && tglSelesai!.isBefore(tglMulai!)) {
                  _showError('Tanggal berakhir harus setelah tanggal mulai');
                  return;
                }
                try {
                  await ref.read(adminServiceProvider).editReward(
                    id: reward.id,
                    nama: namaC.text,
                    deskripsi: deskripsiC.text,
                    poinDibutuhkan: poin,
                    kategori: kategori,
                    tersedia: tersedia,
                    stock: stock,
                    tanggalMulai: tglMulai,
                    tanggalSelesai: tglSelesai,
                  );
                  if (!mounted) return;
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reward berhasil diperbarui'), backgroundColor: Colors.green));
                } catch (e) {
                  _showError(FirebaseExceptionHandler.handle(e));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AdminStyle.primary, foregroundColor: Colors.white),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateField(BuildContext ctx, String label, DateTime? value, ValueChanged<DateTime?> onPicked) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: ctx,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        if (date != null) onPicked(date);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
        ),
        child: Text(value != null ? Formatters.date(value) : 'Pilih tanggal', style: GoogleFonts.poppins(fontSize: 13)),
      ),
    );
  }

  void _konfirmasiToggle(RewardModel reward) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(reward.tersedia ? 'Nonaktifkan Reward' : 'Aktifkan Reward'),
        content: Text('${reward.tersedia ? 'Nonaktifkan' : 'Aktifkan'} "${reward.nama}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(reward.tersedia ? 'Nonaktifkan' : 'Aktifkan', style: TextStyle(color: reward.tersedia ? Colors.orange : Colors.green)),
          ),
        ],
      ),
    );
    if (konfirmasi == true && mounted) {
      await ref.read(adminServiceProvider).toggleReward(reward.id, reward.tersedia);
    }
  }

  void _konfirmasiHapus(RewardModel reward) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Reward'),
        content: Text('Hapus "${reward.nama}"? Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (konfirmasi == true && mounted) {
      await ref.read(adminServiceProvider).hapusReward(reward.id);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminStyle.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tampilTambah,
        backgroundColor: AdminStyle.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Reward'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: ref.read(adminServiceProvider).getRewards(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AdminStyle.primary));
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 12),
                  Text('Gagal memuat data', style: GoogleFonts.poppins(color: AdminStyle.muted)),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => setState(() {}),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];
          final rewards = docs
              .map((d) => RewardModel.fromFirestore(d.data() as Map<String, dynamic>, d.id))
              .toList();
          final filtered = _filterAndSort(rewards);

          return Column(
            children: [
              _buildHeader(rewards.length, filtered.length),
              _buildSearchBar(),
              _buildFilterChips(),
              _buildSortRow(),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.card_giftcard_outlined, color: AdminStyle.muted, size: 60),
                            const SizedBox(height: 12),
                            Text('Tidak ada reward', style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text('Coba ubah filter atau search', style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 13)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) => _buildCard(filtered[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(int total, int filtered) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Text(
            'Reward',
            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AdminStyle.darkText),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: AdminStyle.primary, borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
            child: Text('$filtered', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          hintText: 'Cari reward...',
          prefixIcon: const Icon(Icons.search, color: AdminStyle.primary),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _statusList.map((s) {
                final aktif = _filterStatus == s;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: aktif ? Colors.white : AdminStyle.primary)),
                    selected: aktif,
                    selectedColor: AdminStyle.primary,
                    backgroundColor: Colors.white,
                    onSelected: (_) => setState(() => _filterStatus = s),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ['Semua', ...RewardModel.kategoriList].map((k) {
                final aktif = _filterKategori == k;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(k, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: aktif ? Colors.white : Colors.grey.shade700)),
                    selected: aktif,
                    selectedColor: AdminStyle.primary.withOpacity(0.7),
                    backgroundColor: Colors.white,
                    onSelected: (_) => setState(() => _filterKategori = k),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Row(
        children: [
          const Icon(Icons.sort, size: 18, color: AdminStyle.primary),
          const SizedBox(width: 6),
          DropdownButton<String>(
            value: _sortBy,
            underline: const SizedBox(),
            style: GoogleFonts.poppins(fontSize: 13, color: AdminStyle.primary),
            items: _sortList.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
            onChanged: (v) => setState(() => _sortBy = v!),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(_sortAsc ? Icons.arrow_upward : Icons.arrow_downward, size: 18, color: AdminStyle.primary),
            onPressed: () => setState(() => _sortAsc = !_sortAsc),
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(RewardModel reward) {
    final warnaKat = _warnaKategori(reward.kategori);
    final warnaStatus = _warnaStatus(reward.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
      child: InkWell(
        borderRadius: BorderRadius.circular(AdminStyle.cardRadius),
        onTap: () => _tampilDetail(reward),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: warnaKat.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AdminStyle.cardRadius),
                ),
                child: Icon(_ikonKategori(reward.kategori), color: warnaKat, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(reward.nama, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 14, color: AdminStyle.darkText)),
                    const SizedBox(height: 2),
                    Text(reward.deskripsi, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 12)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.stars, size: 14, color: Colors.amber.shade700),
                        const SizedBox(width: 4),
                        Text('${reward.poinDibutuhkan}', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12, color: AdminStyle.primary)),
                        const SizedBox(width: 12),
                        Icon(Icons.inventory, size: 13, color: AdminStyle.muted),
                        const SizedBox(width: 3),
                        Text('Stock: ${reward.stock}', style: GoogleFonts.poppins(fontSize: 11, color: AdminStyle.muted)),
                        const SizedBox(width: 12),
                        Icon(Icons.swap_horiz, size: 13, color: AdminStyle.muted),
                        const SizedBox(width: 3),
                        Text('${reward.jumlahDitukar}x', style: GoogleFonts.poppins(fontSize: 11, color: AdminStyle.muted)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: warnaStatus.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(reward.status, style: TextStyle(color: warnaStatus, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
