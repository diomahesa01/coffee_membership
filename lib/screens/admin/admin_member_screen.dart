import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/admin_design.dart';
import '../../providers/admin_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../utils/error_handler.dart';

class AdminMemberScreen extends ConsumerStatefulWidget {
  const AdminMemberScreen({super.key});

  @override
  ConsumerState<AdminMemberScreen> createState() =>
      _AdminMemberScreenState();
}

class _AdminMemberScreenState
    extends ConsumerState<AdminMemberScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _levelFilter;
  int _statusFilter = 0;
  String _sortBy = 'nama';
  bool _sortAscending = true;

  final List<String> _levelOptions = [
    'Semua',
    'Bronze',
    'Silver',
    'Gold',
    'Platinum'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<QueryDocumentSnapshot> _filterAndSort(
      List<QueryDocumentSnapshot> docs) {
    var result = docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final nama = (data['nama'] ?? '').toString().toLowerCase();
      final email = (data['email'] ?? '').toString().toLowerCase();
      final noHp = (data['noHp'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();

      if (query.isNotEmpty &&
          !nama.contains(query) &&
          !email.contains(query) &&
          !noHp.contains(query)) {
        return false;
      }

      if (_levelFilter != null &&
          (data['level'] ?? 'Bronze') != _levelFilter) {
        return false;
      }

      if (_statusFilter == 1 && data['isMember'] != true) return false;
      if (_statusFilter == 2 && data['isMember'] == true) return false;

      return true;
    }).toList();

    result.sort((a, b) {
      final da = a.data() as Map<String, dynamic>;
      final db = b.data() as Map<String, dynamic>;
      int cmp;

      switch (_sortBy) {
        case 'poin':
          cmp = ((da['poin'] ?? 0) as int).compareTo((db['poin'] ?? 0) as int);
          break;
        case 'tanggal':
          cmp = (da['createdAt'] as Timestamp?)
                  ?.toDate()
                  .compareTo(
                      (db['createdAt'] as Timestamp?)?.toDate() ?? DateTime(0)) ??
              0;
          break;
        default:
          cmp = ((da['nama'] ?? '') as String)
              .compareTo((db['nama'] ?? '') as String);
      }
      return _sortAscending ? cmp : -cmp;
    });

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminStyle.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showTambahMember,
        backgroundColor: AdminStyle.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah Member'),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterChips(),
          _buildSortRow(),
          Expanded(child: _buildMemberList()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val),
        decoration: InputDecoration(
          hintText: 'Cari nama, email, atau no HP...',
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
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _levelOptions.map((level) {
            final selected = level == 'Semua'
                ? _levelFilter == null
                : _levelFilter == level;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(level, style: AdminStyle.label(size: 12)),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _levelFilter = level == 'Semua' ? null : level;
                  });
                },
                selectedColor: AdminStyle.primary.withOpacity(0.15),
                checkmarkColor: AdminStyle.primary,
                labelStyle: GoogleFonts.poppins(
                  color: selected ? AdminStyle.ink : AdminStyle.muted,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                side: BorderSide(
                  color: selected ? AdminStyle.primary : Colors.grey.shade300,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSortRow() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          _buildStatusFilter(),
          const SizedBox(width: 12),
          _buildSortDropdown(),
          const Spacer(),
          _buildSortToggle(),
        ],
      ),
    );
  }

  Widget _buildStatusFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: _statusFilter,
          isDense: true,
          icon: const Icon(Icons.expand_more, size: 16),
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.black87),
          items: const [
            DropdownMenuItem(value: 0, child: Text('Semua Status')),
            DropdownMenuItem(value: 1, child: Text('Member')),
            DropdownMenuItem(value: 2, child: Text('Non Member')),
          ],
          onChanged: (val) {
            if (val != null) setState(() => _statusFilter = val);
          },
        ),
      ),
    );
  }

  Widget _buildSortDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _sortBy,
          isDense: true,
          icon: const Icon(Icons.expand_more, size: 16),
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.black87),
          items: const [
            DropdownMenuItem(value: 'nama', child: Text('Urut: Nama')),
            DropdownMenuItem(value: 'poin', child: Text('Urut: Poin')),
            DropdownMenuItem(value: 'tanggal', child: Text('Urut: Tanggal')),
          ],
          onChanged: (val) {
            if (val != null) setState(() => _sortBy = val);
          },
        ),
      ),
    );
  }

  Widget _buildSortToggle() {
    return GestureDetector(
      onTap: () => setState(() => _sortAscending = !_sortAscending),
      child: Icon(
        _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
        size: 18,
        color: AdminStyle.primary,
      ),
    );
  }

  Widget _buildMemberList() {
    return StreamBuilder<QuerySnapshot>(
      stream: ref.read(adminServiceProvider).getAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AdminStyle.primary),
          );
        }

        if (snapshot.hasError) {
          return _buildErrorState(
            FirebaseExceptionHandler.handle(snapshot.error),
          );
        }

        final docs = snapshot.data?.docs ?? [];
        final filtered = _filterAndSort(docs);

        if (filtered.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final doc = filtered[index];
              final data = doc.data() as Map<String, dynamic>;
              final uid = doc.id;
              return _buildMemberCard(data, uid);
            },
          ),
        );
      },
    );
  }

  Widget _buildMemberCard(
      Map<String, dynamic> data, String uid) {
    final nama = data['nama'] ?? 'Tanpa Nama';
    final email = data['email'] ?? '-';
    final level = data['level'] ?? 'Bronze';
    final poin = data['poin'] ?? 0;
    final isMember = data['isMember'] ?? false;
    final levelColor = _levelColor(level);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminStyle.cardRadius),
        border: Border.all(color: AdminStyle.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: isMember
                      ? AdminStyle.primary.withOpacity(0.3)
                      : Colors.grey.shade300,
                  child: Text(
                    nama.isNotEmpty ? nama[0].toUpperCase() : '?',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AdminStyle.darkText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: AdminStyle.label(size: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(isMember),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildInfoChip(
                  Icons.emoji_events,
                  level,
                  levelColor,
                ),
                const SizedBox(width: 8),
                _buildInfoChip(
                  Icons.stars,
                  '${Formatters.points(poin)} poin',
                  Colors.amber.shade700,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _actionButton(
                  Icons.search,
                  'Detail',
                  () => _showDetailMember(data, uid),
                ),
                const SizedBox(width: 4),
                _actionButton(
                  Icons.add_circle_outline,
                  '+Poin',
                  () => _showTambahPoin(uid, nama),
                ),
                const SizedBox(width: 4),
                _actionButton(
                  Icons.remove_circle_outline,
                  '-Poin',
                  () => _showKurangiPoin(uid, nama),
                  color: Colors.orange,
                ),
                const SizedBox(width: 4),
                _actionButton(
                  Icons.delete_outline,
                  'Hapus',
                  () => _confirmHapusMember(uid, nama),
                  color: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isMember) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isMember
            ? AdminStyle.primary.withOpacity(0.1)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
      ),
      child: Text(
        isMember ? 'Member' : 'Non Member',
        style: GoogleFonts.poppins(
          fontSize: 10,
          color: isMember ? AdminStyle.primary : AdminStyle.muted,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(
      IconData icon, String label, VoidCallback onTap,
      {Color color = AdminStyle.primary}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 3),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _levelColor(String level) {
    switch (level) {
      case 'Platinum':
        return const Color(0xFF5C6BC0);
      case 'Gold':
        return const Color(0xFF6F4E37);
      case 'Silver':
        return const Color(0xFF607D8B);
      default:
        return const Color(0xFF8D6E63);
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.people_outline,
              color: AdminStyle.muted,
              size: 48,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak Ada Data Member',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AdminStyle.darkText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'Tidak ada member yang cocok dengan pencarian'
                : 'Belum ada member terdaftar',
            textAlign: TextAlign.center,
            style: AdminStyle.body(13),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, color: Colors.red.shade300, size: 48),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AdminStyle.body(13),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailMember(Map<String, dynamic> data, String uid) {
    final nama = data['nama'] ?? 'Member';
    final email = data['email'] ?? '-';
    final noHp = data['noHp'] ?? '-';
    final level = data['level'] ?? 'Bronze';
    final poin = data['poin'] ?? 0;
    final isMember = data['isMember'] ?? false;
    final totalTransaksi = data['totalTransaksi'] ?? 0;
    final kodeReferral = data['kodeReferral'] ?? '-';
    final createdAt = data['createdAt'] != null
        ? (data['createdAt'] as Timestamp).toDate()
        : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (ctx, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(AdminStyle.cardRadius)),
            ),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: isMember
                        ? AdminStyle.primary.withOpacity(0.3)
                        : Colors.grey.shade300,
                    child: Text(
                      nama.isNotEmpty ? nama[0].toUpperCase() : '?',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    nama,
                    style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AdminStyle.darkText,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _levelColor(level).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                    ),
                    child: Text(
                      level,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _levelColor(level),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _detailItem(Icons.email, 'Email', email),
                _detailItem(Icons.phone, 'No HP', noHp),
                _detailItem(
                    Icons.stars, 'Poin', '${Formatters.points(poin)} poin'),
                _detailItem(Icons.monetization_on, 'Total Transaksi',
                    Formatters.currency(totalTransaksi)),
                _detailItem(Icons.emoji_events, 'Status',
                    isMember ? 'Member Aktif' : 'Non Member'),
                _detailItem(Icons.qr_code, 'Kode Referral', kodeReferral),
                _detailItem(
                  Icons.calendar_today,
                  'Bergabung',
                  createdAt != null
                      ? Formatters.date(createdAt)
                      : '-',
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  'Riwayat Poin',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AdminStyle.darkText,
                  ),
                ),
                const SizedBox(height: 12),
                _buildPointHistory(uid),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showTambahPoin(uid, nama);
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Tambah Poin'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AdminStyle.primary,
                          side: const BorderSide(color: AdminStyle.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showKurangiPoin(uid, nama);
                        },
                        icon: const Icon(Icons.remove, size: 18),
                        label: const Text('Kurangi Poin'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.orange,
                          side: const BorderSide(color: Colors.orange),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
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
                      _confirmHapusMember(uid, nama);
                    },
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Nonaktifkan Member'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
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
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                fontSize: 13,
                color: AdminStyle.darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointHistory(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: ref.read(adminServiceProvider).getRiwayatPoin(uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AdminStyle.primary),
            ),
          );
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: AdminStyle.muted),
                const SizedBox(width: 8),
                Text(
                  'Belum ada riwayat poin',
                  style: AdminStyle.label(size: 12),
                ),
              ],
            ),
          );
        }

        return Column(
          children: docs.take(10).map((doc) {
            final d = doc.data() as Map<String, dynamic>;
            final poinDapat = d['poinDapat'] ?? 0;
            final keterangan = d['keterangan'] ?? '-';
            final tanggal = d['tanggal'] != null
                ? (d['tanggal'] as Timestamp).toDate()
                : null;
            final isPoinMasuk = poinDapat >= 0;

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade100),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isPoinMasuk
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isPoinMasuk
                          ? Icons.add
                          : Icons.remove,
                      size: 14,
                      color: isPoinMasuk
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          keterangan,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AdminStyle.darkText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (tanggal != null)
                          Text(
                            Formatters.dateTime(tanggal),
                            style: AdminStyle.label(size: 10),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    '${isPoinMasuk ? '+' : ''}$poinDapat',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isPoinMasuk ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  void _showTambahMember() {
    final namaCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final noHpCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    String selectedLevel = 'Bronze';
    bool isMember = true;
    bool isLoading = false;
    String? errorMessage;

    showDialog(
      context: context,
      barrierDismissible: !isLoading,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
          title: const Text('Tambah Member Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            size: 16, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(errorMessage!,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                TextField(
                  controller: namaCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noHpCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'No HP',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedLevel,
                  decoration: InputDecoration(
                    labelText: 'Level Membership',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                  ),
                  items: ['Bronze', 'Silver', 'Gold', 'Platinum']
                      .map((l) => DropdownMenuItem(
                          value: l, child: Text(l)))
                      .toList(),
                  onChanged: (val) =>
                      setD(() => selectedLevel = val ?? 'Bronze'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: isMember ? 'Member' : 'Non Member',
                  decoration: InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'Member', child: Text('Member')),
                    DropdownMenuItem(
                        value: 'Non Member',
                        child: Text('Non Member')),
                  ],
                  onChanged: (val) =>
                      setD(() => isMember = val == 'Member'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed:
                  isLoading ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      final nama = namaCtrl.text.trim();
                      final email = emailCtrl.text.trim();
                      final noHp = noHpCtrl.text.trim();
                      final password = passwordCtrl.text.trim();

                      if (nama.isEmpty ||
                          email.isEmpty ||
                          noHp.isEmpty ||
                          password.isEmpty) {
                        setD(() =>
                            errorMessage = 'Semua field harus diisi');
                        return;
                      }

                      final emailErr = Validators.email(email);
                      if (emailErr != null) {
                        setD(() => errorMessage = emailErr);
                        return;
                      }

                      final phoneErr = Validators.phone(noHp);
                      if (phoneErr != null) {
                        setD(() => errorMessage = phoneErr);
                        return;
                      }

                      final passErr = Validators.password(password);
                      if (passErr != null) {
                        setD(() => errorMessage = passErr);
                        return;
                      }

                      setD(() {
                        isLoading = true;
                        errorMessage = null;
                      });

                      try {
                        await ref
                            .read(adminServiceProvider)
                            .buatAkunMember(
                              nama: nama,
                              email: email,
                              password: password,
                              noHp: noHp,
                              level: selectedLevel,
                              isMember: isMember,
                            );
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Member berhasil ditambahkan!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          Navigator.pop(ctx);
                        }
                      } catch (e) {
                        setD(() {
                          isLoading = false;
                          errorMessage =
                              FirebaseExceptionHandler.handle(e,
                                  fallback: 'Gagal menambah member');
                        });
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminStyle.primary,
                foregroundColor: Colors.white,
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTambahPoin(String uid, String nama) {
    final poinCtrl = TextEditingController();
    final ketCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
        title: Text('Tambah Poin - $nama'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: poinCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah Poin',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                prefixIcon:
                    const Icon(Icons.stars, color: Colors.amber),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ketCtrl,
              decoration: InputDecoration(
                labelText: 'Keterangan (opsional)',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                prefixIcon:
                    const Icon(Icons.note, color: AdminStyle.primary),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final poin = int.tryParse(poinCtrl.text) ?? 0;
              if (poin <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Jumlah poin harus lebih dari 0'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              await ref.read(adminServiceProvider).tambahPoinManual(
                    uid: uid,
                    poin: poin,
                    keterangan: ketCtrl.text.trim().isEmpty
                        ? 'Bonus poin admin'
                        : ketCtrl.text.trim(),
                  );
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text('+$poin poin berhasil ditambahkan!'),
                    backgroundColor: Colors.green,
                  ),
                );
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminStyle.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  void _showKurangiPoin(String uid, String nama) {
    final poinCtrl = TextEditingController();
    final ketCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
        title: Text('Kurangi Poin - $nama'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: poinCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah Poin',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                prefixIcon: const Icon(Icons.remove_circle_outline,
                    color: Colors.orange),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ketCtrl,
              decoration: InputDecoration(
                labelText: 'Keterangan (opsional)',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                prefixIcon:
                    const Icon(Icons.note, color: AdminStyle.primary),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final poin = int.tryParse(poinCtrl.text) ?? 0;
              if (poin <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Jumlah poin harus lebih dari 0'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              await ref.read(adminServiceProvider).kurangiPoinManual(
                    uid: uid,
                    poin: poin,
                    keterangan: ketCtrl.text.trim().isEmpty
                        ? 'Kurangi poin admin'
                        : ketCtrl.text.trim(),
                  );
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text('-$poin poin berhasil dikurangi!'),
                    backgroundColor: Colors.orange,
                  ),
                );
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Kurangi'),
          ),
        ],
      ),
    );
  }

  void _confirmHapusMember(String uid, String nama) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
        title: const Text('Nonaktifkan Member'),
        content: Text(
          'Yakin ingin menonaktifkan "$nama"?\n\n'
          'Member ini tidak akan bisa mengakses fitur membership.\n'
          'Data tetap tersimpan di database.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ref
                    .read(adminServiceProvider)
                    .nonaktifkanMember(uid);
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text('$nama berhasil dinonaktifkan'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pop(ctx);
                }
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Gagal: ${FirebaseExceptionHandler.handle(e)}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  Navigator.pop(ctx);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Nonaktifkan'),
          ),
        ],
      ),
    );
  }
}
