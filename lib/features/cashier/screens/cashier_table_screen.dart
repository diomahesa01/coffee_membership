import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cashier_table_model.dart';
import '../providers/cashier_provider.dart';

class CashierTableScreen extends ConsumerStatefulWidget {
  const CashierTableScreen({super.key});

  @override
  ConsumerState<CashierTableScreen> createState() => _CashierTableScreenState();
}

class _CashierTableScreenState extends ConsumerState<CashierTableScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int _retryKey = 0;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  void _showAddForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _AddTableScreen()),
    ).then((_) => setState(() => _retryKey++));
  }

  @override
  Widget build(BuildContext context) {
    final tableService = ref.read(cashierTableProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      body: Column(
        children: [
          _buildHeader(),
          _buildSearchBar(),
          _buildAddButton(),
          Expanded(
            child: StreamBuilder<List<CashierTable>>(
              key: ValueKey('tables_$_retryKey'),
              stream: tableService.getTables(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  final error = snapshot.error;
                  debugPrint('[TABLE ERROR] ===== TABLE LOAD FAILED =====');
                  debugPrint('[TABLE ERROR] Type: ${error.runtimeType}');
                  debugPrint('[TABLE ERROR] Message: $error');
                  if (error is FirebaseException) {
                    debugPrint('[TABLE ERROR] Firebase code: ${error.code}');
                    debugPrint('[TABLE ERROR] Firebase message: ${error.message}');
                  }
                  return _buildErrorState();
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF3E2723)),
                  );
                }

                var tables = snapshot.data!;
                if (_searchQuery.isNotEmpty) {
                  tables = tables.where((t) {
                    final name = t.name.toLowerCase();
                    final number = t.tableNumber.toLowerCase();
                    return name.contains(_searchQuery) ||
                        number.contains(_searchQuery);
                  }).toList();
                }

                if (tables.isEmpty) {
                  if (_searchQuery.isNotEmpty) {
                    return _buildNoResultState();
                  }
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: tables.length,
                  itemBuilder: (context, index) {
                    final table = tables[index];
                    return _TableCard(
                      table: table,
                      onDelete: () => _confirmDelete(table),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: const Icon(Icons.arrow_back_rounded,
                  color: Colors.white, size: 24),
            ),
          ),
          Text(
            'Nomor Meja',
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Kelola nomor meja pelanggan',
            style: GoogleFonts.dmSans(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.dmSans(
            color: const Color(0xFF3E2723), fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Cari nomor meja...',
          hintStyle: GoogleFonts.dmSans(
              color: Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded,
              color: Colors.grey[400], size: 22),
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _searchController.clear();
                  },
                  child: Icon(Icons.close_rounded,
                      color: Colors.grey[400], size: 20),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildAddButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: GestureDetector(
        onTap: _showAddForm,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF3E2723),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'Tambah Nomor Meja',
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.table_restaurant_rounded,
                  color: Color(0xFF3E2723), size: 28),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada nomor meja.',
              style: GoogleFonts.dmSans(
                color: Colors.grey[600],
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan nomor meja untuk mulai\nmengelola pesanan pelanggan.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                color: Colors.grey[400],
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 56, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text(
            'Tidak ada nomor meja yang ditemukan.',
            style: GoogleFonts.dmSans(
              color: Colors.grey[500],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 56, color: Colors.red[300]),
          const SizedBox(height: 12),
          Text(
            'Gagal memuat data nomor meja.',
            style: GoogleFonts.dmSans(
              color: Colors.grey[600],
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => setState(() => _retryKey++),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                'Coba Lagi',
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(CashierTable table) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Meja',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
        content: Text(
          'Hapus meja ${table.tableNumber} (${table.name})?',
          style: GoogleFonts.dmSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal',
                style: GoogleFonts.dmSans(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Hapus',
                style: GoogleFonts.dmSans(
                    color: Colors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final service = ref.read(cashierTableProvider);
      await service.deleteTable(table.id);
    }
  }
}

class _AddTableScreen extends ConsumerStatefulWidget {
  const _AddTableScreen();

  @override
  ConsumerState<_AddTableScreen> createState() => _AddTableScreenState();
}

class _AddTableScreenState extends ConsumerState<_AddTableScreen>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _tableNumberController = TextEditingController();
  bool _isSaving = false;
  String? _nameError;
  String? _tableNumberError;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tableNumberController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  bool _validate() {
    final name = _nameController.text.trim();
    final isDineIn = _tabController.index == 0;

    setState(() {
      _nameError = name.isEmpty ? 'Nama harus diisi.' : null;
      if (isDineIn) {
        _tableNumberError =
            _tableNumberController.text.trim().isEmpty
                ? 'Nomor meja harus diisi.'
                : null;
      } else {
        _tableNumberError = null;
      }
    });
    if (isDineIn) {
      return name.isNotEmpty && _tableNumberController.text.trim().isNotEmpty;
    }
    return name.isNotEmpty;
  }

  Future<void> _saveWithContext(BuildContext saveContext) async {
    if (!_validate()) return;

    setState(() => _isSaving = true);

    final service = ref.read(cashierTableProvider);
    final isDineIn = _tabController.index == 0;

    try {
      final customerName = _nameController.text.trim();
      final tableNumber = isDineIn ? _tableNumberController.text.trim() : '';
      final orderType = isDineIn ? 'dine_in' : 'takeaway';

      if (isDineIn) {
        await service.addTable(
          name: customerName,
          tableNumber: tableNumber,
        );
      }

      if (!mounted) return;

      ref.read(activeOrderProvider.notifier).setOrder(
            customerName,
            tableNumber,
            orderType: orderType,
          );

      ref.read(cashierNotificationFeedbackProvider).newOrder();

      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      debugPrint('[TABLE SAVE ERROR] $e');
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(saveContext);
      if (messenger != null && mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan.',
              style: GoogleFonts.dmSans(),
            ),
            backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Tambah Pesanan',
          style: GoogleFonts.playfairDisplay(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFD4A04A),
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withValues(alpha: 0.5),
          labelStyle: GoogleFonts.dmSans(
              fontWeight: FontWeight.w600, fontSize: 14),
          unselectedLabelStyle: GoogleFonts.dmSans(fontSize: 14),
          tabs: const [
            Tab(text: 'Dine-in'),
            Tab(text: 'Takeaway'),
          ],
        ),
        elevation: 0,
      ),
      body: Builder(
        builder: (scaffoldContext) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameController,
                  style: GoogleFonts.dmSans(
                      color: const Color(0xFF3E2723), fontSize: 14),
                  decoration: InputDecoration(
                    labelText: 'Nama Customer',
                    labelStyle: GoogleFonts.dmSans(
                        color: Colors.grey[500], fontSize: 13),
                    errorText: _nameError,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: _tabController.index == 0
                      ? Column(
                          children: [
                            const SizedBox(height: 16),
                            TextField(
                              controller: _tableNumberController,
                              style: GoogleFonts.dmSans(
                                  color: const Color(0xFF3E2723), fontSize: 14),
                              decoration: InputDecoration(
                                labelText: 'Nomor Meja',
                                labelStyle: GoogleFonts.dmSans(
                                    color: Colors.grey[500], fontSize: 13),
                                errorText: _tableNumberError,
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                              ),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : () => _saveWithContext(scaffoldContext),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isSaving
                          ? Colors.grey[400]
                          : const Color(0xFF3E2723),
                      disabledBackgroundColor: Colors.grey[400],
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Menyimpan...',
                                style: GoogleFonts.dmSans(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            'SIMPAN',
                            style: GoogleFonts.dmSans(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TableCard extends StatelessWidget {
  final CashierTable table;
  final VoidCallback onDelete;

  const _TableCard({
    required this.table,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF3E2723).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.table_restaurant_rounded,
                color: Color(0xFF3E2723), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Meja ${table.tableNumber}',
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF3E2723),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.person_rounded,
                        size: 13, color: Colors.grey[400]),
                    const SizedBox(width: 4),
                    Text(
                      table.name,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.green[400],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Terisi',
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: Colors.green[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.delete_outline,
                  size: 16, color: Colors.red[400]),
            ),
          ),
        ],
      ),
    );
  }
}