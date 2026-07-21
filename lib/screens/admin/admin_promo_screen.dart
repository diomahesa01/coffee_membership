import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/admin_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/error_handler.dart';
import '../../models/promo_model.dart';
import '../../constants/admin_design.dart';

class AdminPromoScreen extends ConsumerStatefulWidget {
  const AdminPromoScreen({super.key});

  @override
  ConsumerState<AdminPromoScreen> createState() => _AdminPromoScreenState();
}

class _AdminPromoScreenState extends ConsumerState<AdminPromoScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _statusFilter = 0;
  String _sortBy = 'tanggalMulai';
  bool _sortAscending = false;

  final List<String> _kategoriList = ['Event', 'Diskon', 'Menu Baru', 'Member'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'sedang_berlangsung': return 'Aktif';
      case 'akan_datang': return 'Akan Datang';
      case 'sudah_berakhir': return 'Berakhir';
      default: return 'Nonaktif';
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'sedang_berlangsung': return Colors.green;
      case 'akan_datang': return Colors.blue;
      case 'sudah_berakhir': return Colors.grey;
      default: return Colors.red;
    }
  }

  List<QueryDocumentSnapshot> _filterAndSort(
      List<QueryDocumentSnapshot> docs) {
    var result = docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final judul = (data['judul'] ?? '').toString().toLowerCase();
      final deskripsi = (data['deskripsi'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();

      if (query.isNotEmpty &&
          !judul.contains(query) &&
          !deskripsi.contains(query)) {
        return false;
      }

      final aktif = data['aktif'] == true;
      final mulai = (data['tanggalMulai'] as Timestamp).toDate();
      final selesai = (data['tanggalSelesai'] as Timestamp).toDate();
      final now = DateTime.now();
      final sedangBerlangsung = aktif && now.isAfter(mulai) && now.isBefore(selesai);
      final sudahBerakhir = now.isAfter(selesai);

      if (_statusFilter == 1 && !sedangBerlangsung) return false;
      if (_statusFilter == 2 && !aktif) return false;
      if (_statusFilter == 3 && !sudahBerakhir) return false;

      return true;
    }).toList();

    result.sort((a, b) {
      final da = a.data() as Map<String, dynamic>;
      final db = b.data() as Map<String, dynamic>;
      int cmp;

      switch (_sortBy) {
        case 'tanggalSelesai':
          cmp = (da['tanggalSelesai'] as Timestamp)
              .toDate()
              .compareTo((db['tanggalSelesai'] as Timestamp).toDate());
          break;
        case 'createdAt':
          cmp = (da['createdAt'] as Timestamp?)
                  ?.toDate()
                  .compareTo(
                      (db['createdAt'] as Timestamp?)?.toDate() ?? DateTime(0)) ??
              0;
          break;
        default:
          cmp = (da['tanggalMulai'] as Timestamp)
              .toDate()
              .compareTo((db['tanggalMulai'] as Timestamp).toDate());
      }
      return _sortAscending ? cmp : -cmp;
    });

    return result;
  }

  void _showTambahPromo() {
    final judulCtrl = TextEditingController();
    final deskripsiCtrl = TextEditingController();
    final syaratCtrl = TextEditingController();
    String kategori = 'Event';
    DateTime? tanggalMulai;
    DateTime? tanggalSelesai;
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
          title: Text(
            'Tambah Promo',
            style: AdminStyle.heading('lg'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: judulCtrl,
                  decoration: InputDecoration(
                    labelText: 'Judul Promo',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.campaign_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deskripsiCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.description_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: syaratCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Syarat & Ketentuan (opsional)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.article_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: kategori,
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: _kategoriList
                      .map((k) =>
                          DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (val) =>
                      setStateDialog(() => kategori = val ?? 'Event'),
                ),
                const SizedBox(height: 10),
                _datePickerField(
                  context: context,
                  label: 'Tanggal Mulai',
                  value: tanggalMulai,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now().subtract(
                          const Duration(days: 365)),
                      lastDate: DateTime.now()
                          .add(const Duration(days: 730)),
                    );
                    if (picked != null) {
                      setStateDialog(() => tanggalMulai = picked);
                    }
                  },
                ),
                const SizedBox(height: 10),
                _datePickerField(
                  context: context,
                  label: 'Tanggal Selesai',
                  value: tanggalSelesai,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate:
                          tanggalMulai ?? DateTime.now(),
                      firstDate:
                          tanggalMulai ?? DateTime.now(),
                      lastDate: DateTime.now()
                          .add(const Duration(days: 730)),
                    );
                    if (picked != null) {
                      setStateDialog(() => tanggalSelesai = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      final judul = judulCtrl.text.trim();
                      final deskripsi = deskripsiCtrl.text.trim();

                      if (judul.isEmpty ||
                          tanggalMulai == null ||
                          tanggalSelesai == null) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Judul, tanggal mulai, dan tanggal selesai wajib diisi'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      if (tanggalSelesai!.isBefore(tanggalMulai!)) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Tanggal selesai harus setelah tanggal mulai'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      isLoading = true;

                      try {
                        await ref
                            .read(adminServiceProvider)
                            .tambahPromo(
                              judul: judul,
                              deskripsi: deskripsi,
                              kategori: kategori,
                              tanggalMulai: tanggalMulai!,
                              tanggalSelesai: tanggalSelesai!,
                              syaratKetentuan: syaratCtrl.text.trim(),
                            );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Promo berhasil ditambahkan!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } catch (e) {
                        isLoading = false;
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Gagal: ${FirebaseExceptionHandler.handle(e)}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminStyle.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.buttonRadius)),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditPromo(String id, Map<String, dynamic> data) {
    final judulCtrl = TextEditingController(text: data['judul'] ?? '');
    final deskripsiCtrl =
        TextEditingController(text: data['deskripsi'] ?? '');
    final syaratCtrl =
        TextEditingController(text: data['syaratKetentuan'] ?? '');
    String kategori = data['kategori'] ?? 'Event';
    DateTime tanggalMulai = (data['tanggalMulai'] as Timestamp).toDate();
    DateTime tanggalSelesai =
        (data['tanggalSelesai'] as Timestamp).toDate();
    bool aktif = data['aktif'] ?? true;
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
          title: Text(
            'Edit Promo',
            style: AdminStyle.heading('lg'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: judulCtrl,
                  decoration: InputDecoration(
                    labelText: 'Judul Promo',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.campaign_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deskripsiCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.description_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: syaratCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Syarat & Ketentuan (opsional)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.article_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: kategori,
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: _kategoriList
                      .map((k) =>
                          DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (val) =>
                      setStateDialog(() => kategori = val ?? 'Event'),
                ),
                const SizedBox(height: 10),
                _datePickerField(
                  context: context,
                  label: 'Tanggal Mulai',
                  value: tanggalMulai,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: tanggalMulai,
                      firstDate: DateTime.now()
                          .subtract(const Duration(days: 365)),
                      lastDate: DateTime.now()
                          .add(const Duration(days: 730)),
                    );
                    if (picked != null) {
                      setStateDialog(() => tanggalMulai = picked);
                    }
                  },
                ),
                const SizedBox(height: 10),
                _datePickerField(
                  context: context,
                  label: 'Tanggal Selesai',
                  value: tanggalSelesai,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: tanggalSelesai,
                      firstDate: tanggalMulai,
                      lastDate: DateTime.now()
                          .add(const Duration(days: 730)),
                    );
                    if (picked != null) {
                      setStateDialog(() => tanggalSelesai = picked);
                    }
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text('Status Aktif'),
                    const Spacer(),
                    Switch(
                      value: aktif,
                      activeColor: AdminStyle.primary,
                      onChanged: (val) =>
                          setStateDialog(() => aktif = val),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      final judul = judulCtrl.text.trim();
                      final deskripsi = deskripsiCtrl.text.trim();

                      if (judul.isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text('Judul tidak boleh kosong'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      if (tanggalSelesai.isBefore(tanggalMulai)) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Tanggal selesai harus setelah tanggal mulai'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      isLoading = true;

                      try {
                        await ref
                            .read(adminServiceProvider)
                            .editPromo(
                              id: id,
                              judul: judul,
                              deskripsi: deskripsi,
                              kategori: kategori,
                              tanggalMulai: tanggalMulai,
                              tanggalSelesai: tanggalSelesai,
                              syaratKetentuan: syaratCtrl.text.trim(),
                              aktif: aktif,
                            );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Promo berhasil diubah!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } catch (e) {
                        isLoading = false;
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Gagal: ${FirebaseExceptionHandler.handle(e)}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminStyle.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.buttonRadius)),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _datePickerField({
    required BuildContext context,
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: AdminStyle.divider),
          borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 16, color: AdminStyle.muted),
            const SizedBox(width: 8),
            Text(
              value == null ? label : Formatters.date(value),
              style: AdminStyle.label(
                size: 14,
                color: value == null ? AdminStyle.muted : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailPromo(String id, Map<String, dynamic> data) {
    final promo = PromoModel.fromFirestore(data, id);
    final aktif = data['aktif'] ?? false;
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
    final updatedAt = promo.updatedAt;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        maxChildSize: 0.85,
        minChildSize: 0.3,
        expand: false,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AdminStyle.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AdminStyle.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AdminStyle.smallRadius),
                  ),
                  child: const Icon(Icons.campaign_outlined,
                      color: AdminStyle.primary, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promo.judul,
                        style: AdminStyle.heading('lg'),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color:
                              _statusColor(promo.status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AdminStyle.smallRadius),
                        ),
                        child: Text(
                          _statusLabel(promo.status),
                          style: AdminStyle.label(
                            size: 11,
                            weight: FontWeight.bold,
                            color: _statusColor(promo.status),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _detailItem(Icons.description_outlined, 'Deskripsi', promo.deskripsi),
            _detailItem(Icons.category_outlined, 'Kategori', promo.kategori),
            _detailItem(Icons.calendar_today, 'Tanggal Mulai',
                Formatters.date(promo.tanggalMulai)),
            _detailItem(Icons.calendar_today, 'Tanggal Selesai',
                Formatters.date(promo.tanggalSelesai)),
            if (promo.syaratKetentuan.isNotEmpty)
              _detailItem(Icons.article_outlined, 'Syarat & Ketentuan',
                  promo.syaratKetentuan),
            if (createdAt != null)
              _detailItem(Icons.date_range, 'Dibuat',
                  Formatters.date(createdAt)),
            if (updatedAt != null)
              _detailItem(Icons.edit, 'Terakhir Diubah',
                  Formatters.dateTime(updatedAt)),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showEditPromo(id, data);
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminStyle.primary,
                      side: const BorderSide(color: AdminStyle.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.buttonRadius),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _togglePromo(id, data['judul'] ?? 'Promo', aktif);
                    },
                    icon: Icon(
                      aktif
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                    ),
                    label: Text(aktif ? 'Nonaktifkan' : 'Aktifkan'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: aktif ? Colors.red : Colors.green,
                      side: BorderSide(
                          color: aktif ? Colors.red : Colors.green),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.buttonRadius),
                      ),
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
                  Navigator.pop(ctx);
                  _hapusPromo(id, data['judul'] ?? 'Promo');
                },
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Hapus'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.buttonRadius),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AdminStyle.muted),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AdminStyle.label(size: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AdminStyle.label(
                size: 13,
                weight: FontWeight.w500,
                color: AdminStyle.darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _togglePromo(
      String id, String judul, bool aktifSekarang) async {
    try {
      await ref.read(adminServiceProvider).togglePromo(id, aktifSekarang);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              aktifSekarang
                  ? '$judul berhasil dinonaktifkan'
                  : '$judul berhasil diaktifkan',
            ),
            backgroundColor:
                aktifSekarang ? Colors.red : Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Gagal: ${FirebaseExceptionHandler.handle(e)}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _hapusPromo(String id, String judul) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Promo',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
        content: Text('Hapus "$judul"?\nData yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminStyle.buttonRadius)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await ref.read(adminServiceProvider).hapusPromo(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$judul berhasil dihapus'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Gagal: ${FirebaseExceptionHandler.handle(e)}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminStyle.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showTambahPromo,
        backgroundColor: AdminStyle.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Promo'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: ref.read(adminServiceProvider).getPromos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AdminStyle.primary),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Gagal memuat data',
                      style: AdminStyle.body(16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      FirebaseExceptionHandler.handle(snapshot.error),
                      textAlign: TextAlign.center,
                      style: AdminStyle.body(13),
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () => setState(() {}),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];
          final filtered = _filterAndSort(docs);

          return Column(
            children: [
              _buildHeader(docs.length),
              if (filtered.isEmpty)
                Expanded(
                  child: _buildEmptyState(
                      docs.isEmpty
                          ? 'Belum ada promo'
                          : 'Tidak ada hasil sesuai filter',
                      docs.isEmpty
                          ? 'Tekan tombol + untuk menambah promo baru'
                          : 'Coba ubah filter atau kata kunci pencarian'),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final doc = filtered[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final id = doc.id;
                      return _buildPromoCard(id, data);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(int total) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Cari promo...',
              prefixIcon: const Icon(Icons.search, color: AdminStyle.muted),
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.campaign_outlined,
                        size: 16, color: AdminStyle.primary),
                    const SizedBox(width: 6),
                    Text(
                      '$total Promo',
                      style: AdminStyle.label(
                        size: 13,
                        weight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _buildSortDropdown(),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Semua', 0),
                const SizedBox(width: 8),
                _buildFilterChip('Berlangsung', 1),
                const SizedBox(width: 8),
                _buildFilterChip('Nonaktif', 2),
                const SizedBox(width: 8),
                _buildFilterChip('Berakhir', 3),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final selected = _statusFilter == index;
    return ChoiceChip(
      label: Text(label, style: AdminStyle.label(size: 12)),
      selected: selected,
      onSelected: (_) => setState(() => _statusFilter = index),
      selectedColor: AdminStyle.primary.withOpacity(0.15),
      backgroundColor: Colors.white,
      labelStyle: AdminStyle.label(
        color: selected ? AdminStyle.primary : AdminStyle.muted,
        weight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _buildSortDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _sortBy,
          icon: const Icon(Icons.sort, size: 18, color: AdminStyle.primary),
          items: const [
            DropdownMenuItem(
                value: 'tanggalMulai',
                child: Text('Tgl Mulai', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(
                value: 'tanggalSelesai',
                child: Text('Tgl Berakhir', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(
                value: 'createdAt',
                child: Text('Dibuat', style: TextStyle(fontSize: 12))),
          ],
          onChanged: (val) {
            if (val == _sortBy) {
              setState(() => _sortAscending = !_sortAscending);
            } else {
              setState(() {
                _sortBy = val ?? 'tanggalMulai';
                _sortAscending = false;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AdminStyle.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.campaign_outlined,
                  color: AdminStyle.primary, size: 52),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: AdminStyle.heading('lg'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: AdminStyle.label(size: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCard(String id, Map<String, dynamic> data) {
    final judul = data['judul'] ?? '-';
    final deskripsi = data['deskripsi'] ?? '-';
    final kategori = data['kategori'] ?? 'Event';
    final aktif = data['aktif'] == true;
    final mulai = (data['tanggalMulai'] as Timestamp).toDate();
    final selesai = (data['tanggalSelesai'] as Timestamp).toDate();
    final now = DateTime.now();
    final sedangBerlangsung =
        aktif && now.isAfter(mulai) && now.isBefore(selesai);
    final sudahBerakhir = now.isAfter(selesai);

    String statusText;
    Color statusColor;
    if (sedangBerlangsung) {
      statusText = 'Aktif';
      statusColor = Colors.green;
    } else if (!aktif) {
      statusText = 'Nonaktif';
      statusColor = Colors.red;
    } else if (sudahBerakhir) {
      statusText = 'Berakhir';
      statusColor = Colors.grey;
    } else {
      statusText = 'Akan Datang';
      statusColor = Colors.blue;
    }

    IconData kategoriIcon;
    switch (kategori) {
      case 'Diskon':
        kategoriIcon = Icons.local_offer;
        break;
      case 'Menu Baru':
        kategoriIcon = Icons.restaurant_menu;
        break;
      case 'Member':
        kategoriIcon = Icons.card_membership;
        break;
      default:
        kategoriIcon = Icons.campaign;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: sedangBerlangsung
            ? BorderSide(color: Colors.green.shade200)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetailPromo(id, data),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AdminStyle.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AdminStyle.smallRadius),
                    ),
                    child: Icon(kategoriIcon,
                        color: AdminStyle.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                judul,
                                overflow: TextOverflow.ellipsis,
                                style: AdminStyle.label(
                                  size: 14,
                                  weight: FontWeight.w600,
                                  color: AdminStyle.darkText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius:
                                    BorderRadius.circular(AdminStyle.smallRadius),
                              ),
                              child: Text(
                                statusText,
                                style: AdminStyle.label(
                                  size: 10,
                                  weight: FontWeight.bold,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$kategori | ${Formatters.date(mulai)} - ${Formatters.date(selesai)}',
                          style: AdminStyle.label(size: 11),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AdminStyle.muted),
                ],
              ),
              if (deskripsi.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AdminStyle.label(size: 12),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
