import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/challenge_provider.dart';
import '../../features/challenges/models/challenge_model.dart';
import '../../utils/formatters.dart';
import '../../utils/error_handler.dart';
import '../../constants/admin_design.dart';

class AdminChallengeScreen extends ConsumerStatefulWidget {
  const AdminChallengeScreen({super.key});

  @override
  ConsumerState<AdminChallengeScreen> createState() =>
      _AdminChallengeScreenState();
}

class _AdminChallengeScreenState
    extends ConsumerState<AdminChallengeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _statusFilter = 0;
  int _kategoriFilter = 0;
  String _sortBy = 'tanggalMulai';
  bool _sortAscending = false;

  final List<String> _tipeList = [
    'purchase_count',
    'purchase_nominal',
    'referral',
    'membership',
    'custom'
  ];

  final List<String> _tipeLabel = [
    'Transaksi',
    'Pembelian Produk',
    'Referral',
    'Membership',
    'Custom'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _tipeLabelByValue(String tipe) {
    final idx = _tipeList.indexOf(tipe);
    return idx >= 0 ? _tipeLabel[idx] : tipe;
  }

  List<ChallengeModel> _filterAndSort(List<ChallengeModel> challenges) {
    var result = challenges.where((c) {
      final query = _searchQuery.toLowerCase();
      if (query.isNotEmpty &&
          !c.judul.toLowerCase().contains(query) &&
          !c.deskripsi.toLowerCase().contains(query)) {
        return false;
      }

      if (_statusFilter == 1 && !c.sedangBerlangsung) return false;
      if (_statusFilter == 2 && c.aktif) return false;
      if (_statusFilter == 3 && !c.sudahBerakhir) return false;

      if (_kategoriFilter > 0) {
        final tipe = _tipeList[_kategoriFilter - 1];
        if (c.tipeChallenge != tipe) return false;
      }

      return true;
    }).toList();

    result.sort((a, b) {
      int cmp;
      switch (_sortBy) {
        case 'tanggalSelesai':
          cmp = a.tanggalSelesai.compareTo(b.tanggalSelesai);
          break;
        case 'createdAt':
          cmp = 0;
          break;
        default:
          cmp = a.tanggalMulai.compareTo(b.tanggalMulai);
      }
      return _sortAscending ? cmp : -cmp;
    });

    return result;
  }

  void _showTambahChallenge() {
    final judulCtrl = TextEditingController();
    final deskripsiCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final nominalCtrl = TextEditingController();
    final bonusPoinCtrl = TextEditingController();
    final bonusXpCtrl = TextEditingController();
    String tipeChallenge = 'purchase_count';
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
            'Tambah Challenge',
            style: AdminStyle.heading('lg'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: judulCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Challenge',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.flag_outlined),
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
                DropdownButtonFormField<String>(
                  initialValue: tipeChallenge,
                  decoration: InputDecoration(
                    labelText: 'Kategori Challenge',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: List.generate(_tipeList.length, (i) {
                    return DropdownMenuItem(
                        value: _tipeList[i], child: Text(_tipeLabel[i]));
                  }),
                  onChanged: (val) => setStateDialog(
                      () => tipeChallenge = val ?? 'purchase_count'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: targetCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Target',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                          prefixIcon:
                              const Icon(Icons.shopping_cart_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: nominalCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Target Nominal',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                          prefixIcon:
                              const Icon(Icons.monetization_on_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: bonusPoinCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Bonus Poin',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                          prefixIcon: const Icon(Icons.stars,
                              color: Colors.amber),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: bonusXpCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Bonus XP',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                          prefixIcon: const Icon(Icons.trending_up,
                              color: Colors.purple),
                        ),
                      ),
                    ),
                  ],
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
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 365)),
                      lastDate:
                          DateTime.now().add(const Duration(days: 730)),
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
                      initialDate: tanggalMulai ?? DateTime.now(),
                      firstDate: tanggalMulai ?? DateTime.now(),
                      lastDate:
                          DateTime.now().add(const Duration(days: 730)),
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
                      final targetStr = targetCtrl.text.trim();
                      final bonusPoinStr = bonusPoinCtrl.text.trim();

                      if (judul.isEmpty ||
                          targetStr.isEmpty ||
                          bonusPoinStr.isEmpty ||
                          tanggalMulai == null ||
                          tanggalSelesai == null) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Nama, target, bonus poin, dan tanggal wajib diisi'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      if (tanggalSelesai!.isBefore(tanggalMulai!)) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Tanggal selesai harus setelah tanggal mulai'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      isLoading = true;

                      try {
                        final challenge = ChallengeModel(
                          id: '',
                          judul: judul,
                          deskripsi: deskripsi,
                          tipeChallenge: tipeChallenge,
                          targetTransaksi:
                              int.tryParse(targetStr) ?? 5,
                          targetNominal:
                              int.tryParse(nominalCtrl.text.trim()) ?? 0,
                          bonusPoin: int.tryParse(bonusPoinStr) ?? 0,
                          bonusXp:
                              int.tryParse(bonusXpCtrl.text.trim()) ?? 0,
                          tanggalMulai: tanggalMulai!,
                          tanggalSelesai: tanggalSelesai!,
                        );
                        await ref
                            .read(challengeServiceProvider)
                            .createChallenge(challenge);
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Challenge berhasil ditambahkan!'),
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

  void _showEditChallenge(ChallengeModel challenge) {
    final judulCtrl = TextEditingController(text: challenge.judul);
    final deskripsiCtrl = TextEditingController(text: challenge.deskripsi);
    final targetCtrl = TextEditingController(
        text: challenge.targetTransaksi.toString());
    final nominalCtrl = TextEditingController(
        text: challenge.targetNominal.toString());
    final bonusPoinCtrl =
        TextEditingController(text: challenge.bonusPoin.toString());
    final bonusXpCtrl =
        TextEditingController(text: challenge.bonusXp.toString());
    String tipeChallenge = challenge.tipeChallenge;
    DateTime tanggalMulai = challenge.tanggalMulai;
    DateTime tanggalSelesai = challenge.tanggalSelesai;
    bool aktif = challenge.aktif;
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
            'Edit Challenge',
            style: AdminStyle.heading('lg'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: judulCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Challenge',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.flag_outlined),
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
                DropdownButtonFormField<String>(
                  initialValue: tipeChallenge,
                  decoration: InputDecoration(
                    labelText: 'Kategori Challenge',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: List.generate(_tipeList.length, (i) {
                    return DropdownMenuItem(
                        value: _tipeList[i], child: Text(_tipeLabel[i]));
                  }),
                  onChanged: (val) => setStateDialog(
                      () => tipeChallenge = val ?? 'purchase_count'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: targetCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Target',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: nominalCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Target Nominal',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: bonusPoinCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Bonus Poin',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                          prefixIcon: const Icon(Icons.stars,
                              color: Colors.amber),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: bonusXpCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Bonus XP',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminStyle.inputRadius)),
                          prefixIcon: const Icon(Icons.trending_up,
                              color: Colors.purple),
                        ),
                      ),
                    ),
                  ],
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
                      final targetStr = targetCtrl.text.trim();

                      if (judul.isEmpty || targetStr.isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Nama dan target wajib diisi'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      if (tanggalSelesai.isBefore(tanggalMulai)) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Tanggal selesai harus setelah tanggal mulai'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      isLoading = true;

                      try {
                        final updated = ChallengeModel(
                          id: challenge.id,
                          judul: judul,
                          deskripsi: deskripsi,
                          tipeChallenge: tipeChallenge,
                          targetTransaksi:
                              int.tryParse(targetStr) ?? 5,
                          targetNominal:
                              int.tryParse(nominalCtrl.text.trim()) ?? 0,
                          bonusPoin:
                              int.tryParse(bonusPoinCtrl.text.trim()) ?? 0,
                          bonusXp:
                              int.tryParse(bonusXpCtrl.text.trim()) ?? 0,
                          tanggalMulai: tanggalMulai,
                          tanggalSelesai: tanggalSelesai,
                          aktif: aktif,
                        );
                        await ref
                            .read(challengeServiceProvider)
                            .updateChallenge(updated);
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Challenge berhasil diubah!'),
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
          border: Border.all(color: AdminStyle.muted),
          borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 16, color: AdminStyle.muted),
            const SizedBox(width: 8),
            Text(
              value == null ? label : Formatters.date(value),
              style: TextStyle(
                color: value == null ? AdminStyle.muted : Colors.black,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailChallenge(ChallengeModel challenge) async {
    final peserta = await ref
        .read(challengeServiceProvider)
        .getParticipantCount(challenge.id);

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AdminStyle.cardRadius)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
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
                  color: AdminStyle.muted,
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
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.flag_outlined,
                      color: Colors.purple, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        challenge.judul,
                        style: AdminStyle.heading('lg'),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _statusBadge(challenge),
                          const SizedBox(width: 8),
                          Text(
                            _tipeLabelByValue(challenge.tipeChallenge),
                            style: AdminStyle.label(size: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _detailItem(Icons.description_outlined, 'Deskripsi',
                challenge.deskripsi),
            _detailItem(Icons.shopping_cart_outlined, 'Target',
                '${challenge.targetTransaksi} transaksi'),
            if (challenge.targetNominal > 0)
              _detailItem(Icons.monetization_on_outlined,
                  'Target Nominal', Formatters.currency(challenge.targetNominal)),
            _detailItem(Icons.stars, 'Bonus Poin',
                '${challenge.bonusPoin} poin'),
            if (challenge.bonusXp > 0)
              _detailItem(Icons.trending_up, 'Bonus XP',
                  '${challenge.bonusXp} XP'),
            _detailItem(Icons.calendar_today, 'Mulai',
                Formatters.date(challenge.tanggalMulai)),
            _detailItem(Icons.calendar_today, 'Selesai',
                Formatters.date(challenge.tanggalSelesai)),
            _detailItem(Icons.people_outline, 'Peserta', '$peserta member'),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showEditChallenge(challenge);
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminStyle.primary,
                      side: const BorderSide(color: AdminStyle.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _toggleChallenge(
                          challenge.id, challenge.judul, challenge.aktif);
                    },
                    icon: Icon(
                      challenge.aktif
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                    ),
                    label: Text(
                        challenge.aktif ? 'Nonaktifkan' : 'Aktifkan'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          challenge.aktif ? Colors.red : Colors.green,
                      side: BorderSide(
                          color: challenge.aktif
                              ? Colors.red
                              : Colors.green),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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
                  _hapusChallenge(
                      challenge.id, challenge.judul);
                },
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Hapus'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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

  Widget _statusBadge(ChallengeModel c) {
    String label;
    Color color;
    if (c.sedangBerlangsung) {
      label = 'Aktif';
      color = Colors.green;
    } else if (!c.aktif) {
      label = 'Nonaktif';
      color = Colors.red;
    } else if (c.sudahBerakhir) {
      label = 'Berakhir';
      color = Colors.grey;
    } else {
      label = 'Akan Datang';
      color = Colors.blue;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AdminStyle.smallRadius),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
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
              style: AdminStyle.label(size: 13, weight: FontWeight.w500, color: AdminStyle.darkText),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleChallenge(
      String id, String judul, bool aktifSekarang) async {
    try {
      await ref
          .read(challengeServiceProvider)
          .toggleChallenge(id, aktifSekarang);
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

  Future<void> _hapusChallenge(String id, String judul) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Challenge',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
            'Hapus "$judul"?\nData yang dihapus tidak bisa dikembalikan.'),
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
      await ref.read(challengeServiceProvider).deleteChallenge(id);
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
        onPressed: _showTambahChallenge,
        backgroundColor: AdminStyle.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Challenge'),
      ),
      body: Consumer(
        builder: (context, ref, _) {
          final challengesAsync = ref.watch(allChallengesProvider);

          return challengesAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AdminStyle.primary),
            ),
            error: (error, _) => Center(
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
                      style: AdminStyle.label(size: 16, color: AdminStyle.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      FirebaseExceptionHandler.handle(error),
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
            ),
            data: (challenges) {
              final filtered = _filterAndSort(challenges);

              return Column(
                children: [
                  _buildHeader(challenges.length),
                  if (filtered.isEmpty)
                    Expanded(
                      child: _buildEmptyState(
                          challenges.isEmpty
                              ? 'Belum ada challenge'
                              : 'Tidak ada hasil sesuai filter',
                          challenges.isEmpty
                              ? 'Tekan tombol + untuk menambah challenge baru'
                              : 'Coba ubah filter atau kata kunci pencarian'),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        padding:
                            const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final challenge = filtered[index];
                          return _buildChallengeCard(challenge);
                        },
                      ),
                    ),
                ],
              );
            },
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
              hintText: 'Cari challenge...',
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
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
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
                  borderRadius: BorderRadius.circular(AdminStyle.smallRadius),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.flag_outlined,
                        size: 16, color: AdminStyle.primary),
                    const SizedBox(width: 6),
                    Text(
                      '$total Challenge',
                      style: AdminStyle.label(weight: FontWeight.bold, size: 13),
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
                _buildFilterChip('Semua', 0, isStatus: true),
                const SizedBox(width: 8),
                _buildFilterChip('Aktif', 1, isStatus: true),
                const SizedBox(width: 8),
                _buildFilterChip('Nonaktif', 2, isStatus: true),
                const SizedBox(width: 8),
                _buildFilterChip('Berakhir', 3, isStatus: true),
                const SizedBox(width: 16),
                _buildFilterChip('Transaksi', 1, isStatus: false),
                const SizedBox(width: 8),
                _buildFilterChip('Produk', 2, isStatus: false),
                const SizedBox(width: 8),
                _buildFilterChip('Referral', 3, isStatus: false),
                const SizedBox(width: 8),
                _buildFilterChip('Member', 4, isStatus: false),
                const SizedBox(width: 8),
                _buildFilterChip('Custom', 5, isStatus: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index,
      {required bool isStatus}) {
    final selected =
        isStatus ? _statusFilter == index : _kategoriFilter == index;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      selected: selected,
      onSelected: (_) {
        setState(() {
          if (isStatus) {
            _statusFilter = index;
          } else {
            _kategoriFilter = index;
          }
        });
      },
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

  Widget _buildSortDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminStyle.smallRadius),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _sortBy,
          icon:
              const Icon(Icons.sort, size: 18, color: AdminStyle.primary),
          items: const [
            DropdownMenuItem(
                value: 'tanggalMulai',
                child:
                    Text('Tgl Mulai', style: TextStyle(fontSize: 12))),
            DropdownMenuItem(
                value: 'tanggalSelesai',
                child: Text('Tgl Berakhir',
                    style: TextStyle(fontSize: 12))),
            DropdownMenuItem(
                value: 'createdAt',
                child:
                    Text('Dibuat', style: TextStyle(fontSize: 12))),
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
              child: const Icon(Icons.flag_outlined,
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

  Widget _buildChallengeCard(ChallengeModel challenge) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: challenge.sedangBerlangsung
            ? BorderSide(color: Colors.purple.shade200)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetailChallenge(challenge),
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
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(AdminStyle.smallRadius),
                    ),
                    child: const Icon(Icons.flag_outlined,
                        color: Colors.purple, size: 20),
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
                                challenge.judul,
                                overflow: TextOverflow.ellipsis,
                                style: AdminStyle.heading('sm'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _statusBadge(challenge),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_tipeLabelByValue(challenge.tipeChallenge)} | ${challenge.targetTransaksi}x transaksi | +${challenge.bonusPoin} poin',
                          style: AdminStyle.label(size: 11),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AdminStyle.muted),
                ],
              ),
              if (challenge.deskripsi.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  challenge.deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AdminStyle.body(12),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today,
                      size: 12, color: AdminStyle.muted),
                  const SizedBox(width: 4),
                  Text(
                    '${Formatters.date(challenge.tanggalMulai)} - ${Formatters.date(challenge.tanggalSelesai)}',
                    style: AdminStyle.label(size: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
