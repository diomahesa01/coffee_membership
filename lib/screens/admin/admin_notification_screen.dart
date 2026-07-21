import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/notification_model.dart';
import '../../providers/admin_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/error_handler.dart';
import '../../constants/admin_design.dart';

class AdminNotificationScreen extends ConsumerStatefulWidget {
  const AdminNotificationScreen({super.key});

  @override
  ConsumerState<AdminNotificationScreen> createState() => _AdminNotificationScreenState();
}

class _AdminNotificationScreenState extends ConsumerState<AdminNotificationScreen> {
  final _searchController = TextEditingController();

  String _searchQuery = '';
  String _filterStatus = 'Semua';
  String _filterTipe = 'Semua';
  String _sortBy = 'Terbaru';

  final List<String> _statusList = ['Semua', 'Draft', 'Terjadwal', 'Terkirim', 'Gagal'];
  final List<String> _sortList = ['Terbaru', 'Terlama'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _ikonTipe(String tipe) {
    switch (tipe) {
      case 'Promo': return Icons.local_offer;
      case 'Challenge': return Icons.flag;
      case 'Reward': return Icons.card_giftcard;
      case 'Membership': return Icons.stars;
      default: return Icons.campaign;
    }
  }

  Color _warnaTipe(String tipe) {
    switch (tipe) {
      case 'Promo': return Colors.orange;
      case 'Challenge': return Colors.purple;
      case 'Reward': return Colors.green;
      case 'Membership': return Colors.blue;
      default: return AdminStyle.primary;
    }
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Draft': return Colors.grey;
      case 'Terjadwal': return Colors.blue;
      case 'Terkirim': return Colors.green;
      case 'Gagal': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _targetLabel(String targetType, String? tier) {
    switch (targetType) {
      case 'all_users': return 'Semua Member';
      case 'active_members': return 'Member Aktif';
      case 'membership_tier': return 'Tier: ${tier ?? '-'}';
      case 'specific_user': return 'Member Tertentu';
      default: return targetType;
    }
  }

  List<NotificationModel> _filterAndSort(List<NotificationModel> list) {
    var result = list.where((n) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!n.judul.toLowerCase().contains(q) && !n.isi.toLowerCase().contains(q)) return false;
      }
      if (_filterStatus != 'Semua' && n.status != _filterStatus) return false;
      if (_filterTipe != 'Semua' && n.tipe != _filterTipe) return false;
      return true;
    }).toList();

    result.sort((a, b) {
      final tA = a.createdAt ?? DateTime(0);
      final tB = b.createdAt ?? DateTime(0);
      return _sortBy == 'Terbaru' ? tB.compareTo(tA) : tA.compareTo(tB);
    });

    return result;
  }

  void _tampilDetail(NotificationModel notif) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AdminStyle.cardRadius)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.85,
        minChildSize: 0.35,
        expand: false,
        builder: (_, sc) => _buildDetailSheet(notif, sc),
      ),
    );
  }

  Widget _buildDetailSheet(NotificationModel notif, ScrollController sc) {
    final warnaTipe = _warnaTipe(notif.tipe);
    final warnaStatus = _warnaStatus(notif.status);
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
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: warnaTipe.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(_ikonTipe(notif.tipe), color: warnaTipe, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(notif.judul, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.bold, color: AdminStyle.darkText)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: warnaTipe.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(notif.tipe, style: TextStyle(color: warnaTipe, fontSize: 10, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: warnaStatus.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(notif.status, style: TextStyle(color: warnaStatus, fontSize: 10, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _detailField('Pesan', notif.isi),
          _detailField('Target', _targetLabel(notif.targetType, notif.targetTier)),
          if (notif.createdAt != null) _detailField('Dibuat', Formatters.date(notif.createdAt!)),
          if (notif.sentAt != null) _detailField('Dikirim', Formatters.date(notif.sentAt!)),
          if (notif.jumlahPenerima > 0) _detailField('Penerima', '${notif.jumlahPenerima} member'),
          const SizedBox(height: 24),
          if (notif.isDraft || notif.isTerjadwal)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _tampilEdit(notif);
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
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _konfirmasiKirim(notif);
                    },
                    icon: const Icon(Icons.send, size: 18),
                    label: const Text('Kirim'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminStyle.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          if (notif.isDraft || notif.isTerjadwal) const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _konfirmasiHapus(notif);
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Hapus Notifikasi'),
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
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 13)),
          ),
          Expanded(child: Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 13))),
        ],
      ),
    );
  }

  void _tampilTambah() {
    final judulC = TextEditingController();
    final isiC = TextEditingController();
    String tipe = NotificationModel.tipeList.first;
    String targetType = 'all_users';
    String? targetTier;
    String? targetId;
    DateTime? jadwalKirim;
    final uidController = TextEditingController();
    final tierController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
          title: const Text('Buat Notifikasi'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: judulC,
                  decoration: InputDecoration(labelText: 'Judul', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: isiC,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: 'Isi Pesan', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: tipe,
                  decoration: InputDecoration(labelText: 'Jenis Notifikasi', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                  items: NotificationModel.tipeList.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setDState(() => tipe = v!),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: targetType,
                  decoration: InputDecoration(labelText: 'Target', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                  items: NotificationModel.targetList.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setDState(() {
                    targetType = v!;
                    if (targetType == 'Member Tertentu') uidController.text = '';
                    if (targetType == 'Member Berdasarkan Tier') tierController.text = '';
                  }),
                ),
                if (targetType == 'Member Berdasarkan Tier') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: tierController,
                    decoration: InputDecoration(
                      labelText: 'Tier (contoh: Gold)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    ),
                    onChanged: (v) => targetTier = v,
                  ),
                ],
                if (targetType == 'Member Tertentu') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: uidController,
                    decoration: InputDecoration(
                      labelText: 'UID Member',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    ),
                    onChanged: (v) => targetId = v,
                  ),
                ],
                const SizedBox(height: 10),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: ctx2,
                      initialDate: jadwalKirim ?? DateTime.now().add(const Duration(hours: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2035),
                    );
                    if (date != null) {
                      final time = await showTimePicker(
                        context: ctx2,
                        initialTime: TimeOfDay.fromDateTime(jadwalKirim ?? DateTime.now()),
                      );
                      if (time != null) {
                        setDState(() => jadwalKirim = DateTime(date.year, date.month, date.day, time.hour, time.minute));
                      }
                    }
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Jadwal Kirim (opsional)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    ),
                    child: Text(jadwalKirim != null ? Formatters.date(jadwalKirim!) : 'Kirim sekarang', style: GoogleFonts.poppins(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (judulC.text.isEmpty) { _showError('Judul wajib diisi'); return; }
                if (isiC.text.isEmpty) { _showError('Isi pesan wajib diisi'); return; }
                final mappedTarget = _mapTarget(targetType);
                final mappedTier = mappedTarget == 'membership_tier' ? targetTier : null;
                final mappedId = mappedTarget == 'specific_user' ? targetId : null;
                try {
                  await ref.read(adminServiceProvider).tambahNotifikasi(
                    judul: judulC.text,
                    isi: isiC.text,
                    tipe: tipe,
                    targetType: mappedTarget,
                    targetTier: mappedTier,
                    targetId: mappedId,
                    jadwalKirim: jadwalKirim,
                  );
                  if (!mounted) return;
                  Navigator.pop(ctx);
                  _showSuccess('Notifikasi berhasil dibuat');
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

  void _tampilEdit(NotificationModel notif) {
    final judulC = TextEditingController(text: notif.judul);
    final isiC = TextEditingController(text: notif.isi);
    String tipe = notif.tipe;
    String targetType = _reverseTarget(notif.targetType);
    String? targetTier = notif.targetTier;
    String? targetId = notif.targetId;
    final uidController = TextEditingController(text: notif.targetId ?? '');
    final tierController = TextEditingController(text: notif.targetTier ?? '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
          title: const Text('Edit Notifikasi'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: judulC,
                  decoration: InputDecoration(labelText: 'Judul', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: isiC,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: 'Isi Pesan', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: tipe,
                  decoration: InputDecoration(labelText: 'Jenis Notifikasi', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                  items: NotificationModel.tipeList.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setDState(() => tipe = v!),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: targetType,
                  decoration: InputDecoration(labelText: 'Target', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                  items: NotificationModel.targetList.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setDState(() {
                    targetType = v!;
                    if (targetType == 'Member Tertentu') uidController.text = targetId ?? '';
                    if (targetType == 'Member Berdasarkan Tier') tierController.text = targetTier ?? '';
                  }),
                ),
                if (targetType == 'Member Berdasarkan Tier') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: tierController,
                    decoration: InputDecoration(labelText: 'Tier', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                    onChanged: (v) => targetTier = v,
                  ),
                ],
                if (targetType == 'Member Tertentu') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: uidController,
                    decoration: InputDecoration(labelText: 'UID Member', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                    onChanged: (v) => targetId = v,
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (judulC.text.isEmpty) { _showError('Judul wajib diisi'); return; }
                if (isiC.text.isEmpty) { _showError('Isi pesan wajib diisi'); return; }
                final mappedTarget = _mapTarget(targetType);
                try {
                  await ref.read(adminServiceProvider).editNotifikasi(
                    id: notif.id,
                    judul: judulC.text,
                    isi: isiC.text,
                    tipe: tipe,
                    targetType: mappedTarget,
                    targetTier: mappedTarget == 'membership_tier' ? targetTier : null,
                    targetId: mappedTarget == 'specific_user' ? targetId : null,
                  );
                  if (!mounted) return;
                  Navigator.pop(ctx);
                  _showSuccess('Notifikasi berhasil diperbarui');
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

  String _mapTarget(String label) {
    switch (label) {
      case 'Semua Member': return 'all_users';
      case 'Member Aktif': return 'active_members';
      case 'Member Berdasarkan Tier': return 'membership_tier';
      case 'Member Tertentu': return 'specific_user';
      default: return 'all_users';
    }
  }

  String _reverseTarget(String type) {
    switch (type) {
      case 'all_users': return 'Semua Member';
      case 'active_members': return 'Member Aktif';
      case 'membership_tier': return 'Member Berdasarkan Tier';
      case 'specific_user': return 'Member Tertentu';
      default: return 'Semua Member';
    }
  }

  void _konfirmasiKirim(NotificationModel notif) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kirim Notifikasi'),
        content: Text('Kirim "${notif.judul}" ke semua member?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AdminStyle.primary, foregroundColor: Colors.white),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    if (konfirmasi == true && mounted) {
      try {
        await ref.read(adminServiceProvider).kirimNotifikasi(notif.id);
        _showSuccess('Notifikasi berhasil dikirim');
      } catch (e) {
        _showError(FirebaseExceptionHandler.handle(e));
      }
    }
  }

  void _konfirmasiHapus(NotificationModel notif) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Notifikasi'),
        content: Text('Hapus "${notif.judul}"? Tindakan ini tidak bisa dibatalkan.'),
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
      await ref.read(adminServiceProvider).hapusNotifikasi(notif.id);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _showSuccess(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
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
        label: const Text('Buat Notifikasi'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: ref.read(adminServiceProvider).getNotifikasiStream(),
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
          final notifs = docs
              .map((d) => NotificationModel.fromFirestore(d.data() as Map<String, dynamic>, d.id))
              .toList();
          final filtered = _filterAndSort(notifs);

          return Column(
            children: [
              _buildHeader(notifs.length, filtered.length),
              _buildSearchBar(),
              _buildFilterChips(),
              _buildSortRow(),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_none, color: AdminStyle.muted, size: 60),
                            const SizedBox(height: 12),
                            Text('Tidak ada notifikasi', style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 16)),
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
            'Notifikasi',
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
          hintText: 'Cari notifikasi...',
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
              children: ['Semua', ...NotificationModel.tipeList].map((t) {
                final aktif = _filterTipe == t;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: aktif ? Colors.white : Colors.grey.shade700)),
                    selected: aktif,
                    selectedColor: AdminStyle.primary.withOpacity(0.7),
                    backgroundColor: Colors.white,
                    onSelected: (_) => setState(() => _filterTipe = t),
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
        ],
      ),
    );
  }

  Widget _buildCard(NotificationModel notif) {
    final warnaTipe = _warnaTipe(notif.tipe);
    final warnaStatus = _warnaStatus(notif.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
      child: InkWell(
        borderRadius: BorderRadius.circular(AdminStyle.cardRadius),
        onTap: () => _tampilDetail(notif),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: warnaTipe.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AdminStyle.cardRadius),
                ),
                child: Icon(_ikonTipe(notif.tipe), color: warnaTipe, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(notif.judul, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 14, color: AdminStyle.darkText)),
                    const SizedBox(height: 2),
                    Text(notif.isi, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 12)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: warnaStatus.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(notif.status, style: TextStyle(color: warnaStatus, fontSize: 9, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 8),
                        Text(_targetLabel(notif.targetType, notif.targetTier),
                            style: GoogleFonts.poppins(fontSize: 10, color: AdminStyle.muted)),
                        if (notif.createdAt != null) ...[
                          const SizedBox(width: 8),
                          Text(Formatters.date(notif.createdAt!), style: GoogleFonts.poppins(fontSize: 10, color: AdminStyle.muted)),
                        ],
                      ],
                    ),
                  ],
                ),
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
