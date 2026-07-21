import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/admin_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../utils/error_handler.dart';
import '../../constants/admin_design.dart';

class AdminKasirScreen extends ConsumerStatefulWidget {
  const AdminKasirScreen({super.key});

  @override
  ConsumerState<AdminKasirScreen> createState() => _AdminKasirScreenState();
}

class _AdminKasirScreenState extends ConsumerState<AdminKasirScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _statusFilter = 0;
  String _sortBy = 'nama';
  bool _sortAscending = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<QueryDocumentSnapshot> _filterAndSort(
      List<QueryDocumentSnapshot> docs) {
    var result = docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final isKasir = data['isKasir'] == true || data['role'] == 'kasir';

      if (!isKasir) return false;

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

      if (_statusFilter == 1 && data['isActive'] != true) return false;
      if (_statusFilter == 2 && data['isActive'] == true) return false;

      return true;
    }).toList();

    result.sort((a, b) {
      final da = a.data() as Map<String, dynamic>;
      final db = b.data() as Map<String, dynamic>;
      int cmp;

      switch (_sortBy) {
        case 'tanggal':
          cmp = (da['createdAt'] as Timestamp?)
                  ?.toDate()
                  .compareTo(
                      (db['createdAt'] as Timestamp?)?.toDate() ?? DateTime(0)) ??
              0;
          break;
        case 'status':
          cmp = ((da['isActive'] == true) ? 1 : 0)
              .compareTo((db['isActive'] == true) ? 1 : 0);
          break;
        default:
          cmp = ((da['nama'] ?? '') as String)
              .compareTo((db['nama'] ?? '') as String);
      }
      return _sortAscending ? cmp : -cmp;
    });

    return result;
  }

  void _showTambahKasir() {
    final namaCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final noHpCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    bool isLoading = false;
    String errorMessage = '';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
        title: Text(
          'Tambah Kasir',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AdminStyle.darkText,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaCtrl,
                decoration: InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                  prefixIcon: const Icon(Icons.person_outline),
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
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noHpCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'No. HP (opsional)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                  prefixIcon: const Icon(Icons.phone_outlined),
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
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
              ),
              if (errorMessage.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(errorMessage,
                            style: const TextStyle(
                                color: Colors.red, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ],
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
                    final nama = namaCtrl.text.trim();
                    final email = emailCtrl.text.trim();
                    final noHp = noHpCtrl.text.trim();
                    final password = passwordCtrl.text.trim();

                    if (nama.isEmpty ||
                        email.isEmpty ||
                        password.isEmpty) {
                      errorMessage = 'Nama, Email, dan Password wajib diisi';
                      return;
                    }

                    final emailErr = Validators.email(email);
                    if (emailErr != null) {
                      errorMessage = emailErr;
                      return;
                    }

                    final passErr = Validators.password(password);
                    if (passErr != null) {
                      errorMessage = passErr;
                      return;
                    }

                    isLoading = true;
                    errorMessage = '';

                    try {
                      await ref
                          .read(adminServiceProvider)
                          .buatAkunKasir(
                            nama: nama,
                            email: email,
                            password: password,
                            noHp: noHp,
                          );
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        _showInfoAkun(nama, email, password);
                      }
                    } catch (e) {
                      isLoading = false;
                      errorMessage =
                          FirebaseExceptionHandler.handle(e,
                              fallback: 'Gagal membuat akun. Email mungkin sudah digunakan.');
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminStyle.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  void _showInfoAkun(String nama, String email, String password) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle,
                  color: Colors.green, size: 44),
            ),
            const SizedBox(height: 16),
            Text(
              'Akun Kasir Dibuat!',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: AdminStyle.darkText,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AdminStyle.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow('Nama', nama, ctx),
                  const Divider(height: 16),
                  _infoRow('Email', email, ctx),
                  const Divider(height: 16),
                  _infoRowPassword('Password', password, ctx),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      color: Colors.amber.shade700, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Bagikan info ini ke kasir. Password hanya tampil sekali ini.',
                      style: TextStyle(
                          color: Colors.amber.shade800,
                          fontSize: 12,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminStyle.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
              ),
              child: const Text('Selesai'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, BuildContext ctx) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 12)),
        Row(
          children: [
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text('$label disalin!'),
                    backgroundColor: AdminStyle.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                  ),
                );
              },
              child: const Icon(Icons.copy, size: 14, color: AdminStyle.muted),
            ),
          ],
        ),
      ],
    );
  }

  Widget _infoRowPassword(String label, String value, BuildContext ctx) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 12)),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AdminStyle.primary,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: Colors.white)),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text('Password disalin!'),
                    backgroundColor: AdminStyle.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                  ),
                );
              },
              child: const Icon(Icons.copy, size: 14, color: AdminStyle.muted),
            ),
          ],
        ),
      ],
    );
  }

  void _showDetailKasir(
      String uid, Map<String, dynamic> data) {
    final nama = data['nama'] ?? 'Kasir';
    final email = data['email'] ?? '-';
    final noHp = data['noHp'] ?? '-';
    final isActive = data['isActive'] == true;
    final role = data['role'] ?? 'kasir';
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AdminStyle.cardRadius)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        maxChildSize: 0.8,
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
                  color: AdminStyle.muted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: CircleAvatar(
                radius: 36,
                backgroundColor: isActive
                    ? AdminStyle.primary.withOpacity(0.3)
                    : AdminStyle.muted,
                child: Text(
                  nama.isNotEmpty ? nama[0].toUpperCase() : 'K',
                  style: const TextStyle(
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
                  fontWeight: FontWeight.bold,
                  color: AdminStyle.darkText,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                ),
                child: Text(
                  isActive ? 'Aktif' : 'Nonaktif',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _detailItem(Icons.email, 'Email', email),
            _detailItem(Icons.phone, 'No HP', noHp),
            _detailItem(Icons.badge_outlined, 'Role', role),
            _detailItem(
              Icons.calendar_today,
              'Dibuat',
              createdAt != null
                  ? Formatters.date(createdAt)
                  : '-',
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showEditKasir(uid, nama, noHp);
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit'),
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
                      _confirmToggle(uid, nama, isActive);
                    },
                    icon: Icon(
                      isActive
                          ? Icons.block
                          : Icons.check_circle_outline,
                      size: 18,
                    ),
                    label: Text(
                        isActive ? 'Nonaktifkan' : 'Aktifkan'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          isActive ? Colors.red : Colors.green,
                      side: BorderSide(
                          color: isActive ? Colors.red : Colors.green),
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
                  _confirmHapus(uid, nama);
                },
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Hapus'),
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
      ),
    );
  }

  void _showEditKasir(String uid, String namaLama, String noHpLama) {
    final namaCtrl = TextEditingController(text: namaLama);
    final noHpCtrl = TextEditingController(text: noHpLama);
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
        title: Text(
          'Edit Kasir',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AdminStyle.darkText,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: namaCtrl,
              decoration: InputDecoration(
                labelText: 'Nama',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noHpCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'No. HP',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
          ],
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
                    final nama = namaCtrl.text.trim();
                    final noHp = noHpCtrl.text.trim();

                    if (nama.isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('Nama tidak boleh kosong')),
                      );
                      return;
                    }

                    isLoading = true;

                    try {
                      await ref
                          .read(adminServiceProvider)
                          .editKasir(uid: uid, nama: nama, noHp: noHp);
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text('Data kasir berhasil diubah!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    } catch (e) {
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                      }
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Gagal: ${FirebaseExceptionHandler.handle(e, fallback: "Email mungkin sudah digunakan")}'),
                            backgroundColor: Colors.red,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                          ),
                        );
                      }
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminStyle.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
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
    );
  }

  Future<void> _confirmToggle(
      String uid, String nama, bool aktifSekarang) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(
            aktifSekarang ? 'Nonaktifkan Kasir?' : 'Aktifkan Kasir?',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          aktifSekarang
              ? '$nama tidak akan bisa login sebagai kasir'
              : '$nama akan bisa login sebagai kasir kembali',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  aktifSekarang ? Colors.red : AdminStyle.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
            ),
            child: Text(aktifSekarang ? 'Nonaktifkan' : 'Aktifkan'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await ref.read(adminServiceProvider).toggleKasir(uid, aktifSekarang);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              aktifSekarang
                  ? '$nama berhasil dinonaktifkan'
                  : '$nama berhasil diaktifkan',
            ),
            backgroundColor:
                aktifSekarang ? Colors.red : Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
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

  Future<void> _confirmHapus(String uid, String nama) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Kasir?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          '$nama akan dihapus permanen dari daftar kasir.\n\n'
          'Akun Firebase tetap ada tetapi tidak bisa login sebagai kasir.',
        ),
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
                  borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await ref.read(adminServiceProvider).hapusKasir(uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$nama berhasil dihapus'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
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
              style: GoogleFonts.poppins(
                color: AdminStyle.muted,
                fontSize: 13,
              ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminStyle.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showTambahKasir,
        backgroundColor: AdminStyle.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kasir'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: ref.read(adminServiceProvider).getAllKasirAccounts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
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
                      style: GoogleFonts.poppins(
                        color: AdminStyle.textSecondary,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      FirebaseExceptionHandler.handle(snapshot.error),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: AdminStyle.muted,
                        fontSize: 13,
                      ),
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
                          ? 'Belum ada akun kasir'
                          : 'Tidak ada hasil sesuai filter',
                      docs.isEmpty
                          ? 'Tekan tombol + untuk menambah kasir baru'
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
                      final uid = doc.id;
                      final nama = data['nama'] ?? 'Kasir';
                      final email = data['email'] ?? '-';
                      final noHp = data['noHp'] ?? '';
                      final isActive = data['isActive'] == true;

                      return _buildKasirCard(
                          uid, nama, email, noHp, isActive, data);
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
              hintText: 'Cari kasir...',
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
                    const Icon(Icons.people_outline,
                        size: 16, color: AdminStyle.primary),
                    const SizedBox(width: 6),
                    Text(
                      '$total Kasir',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _buildFilterDropdown(),
              const SizedBox(width: 8),
              _buildFilterDropdown(),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatusChip('Semua', 0),
                const SizedBox(width: 8),
                _buildStatusChip('Aktif', 1),
                const SizedBox(width: 8),
                _buildStatusChip('Nonaktif', 2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, int index) {
    final selected = _statusFilter == index;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: selected,
      onSelected: (_) => setState(() => _statusFilter = index),
      selectedColor: AdminStyle.primary.withOpacity(0.15),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? AdminStyle.primary : AdminStyle.muted,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _buildFilterDropdown() {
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
            DropdownMenuItem(value: 'nama', child: Text('Nama', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: 'tanggal', child: Text('Tanggal', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(value: 'status', child: Text('Status', style: TextStyle(fontSize: 12))),
          ],
          onChanged: (val) {
            if (val == _sortBy) {
              setState(() => _sortAscending = !_sortAscending);
            } else {
              setState(() {
                _sortBy = val ?? 'nama';
                _sortAscending = true;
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
              child: const Icon(Icons.badge_outlined,
                  color: AdminStyle.primary, size: 52),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AdminStyle.darkText,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                color: AdminStyle.muted,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKasirCard(
    String uid,
    String nama,
    String email,
    String noHp,
    bool isActive,
    Map<String, dynamic> data,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
        onTap: () => _showDetailKasir(uid, data),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: isActive
                    ? AdminStyle.primary.withOpacity(0.3)
                    : AdminStyle.muted,
                child: Text(
                  nama.isNotEmpty ? nama[0].toUpperCase() : 'K',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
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
                            nama,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: AdminStyle.darkText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.green.shade50
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                          ),
                          child: Text(
                            isActive ? 'Aktif' : 'Nonaktif',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isActive
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: GoogleFonts.poppins(
                        color: AdminStyle.muted,
                        fontSize: 12,
                      ),
                    ),
                    if (noHp.isNotEmpty)
                      Text(
                        noHp,
                        style: GoogleFonts.poppins(
                          color: AdminStyle.muted,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AdminStyle.muted),
            ],
          ),
        ),
      ),
    );
  }
}
