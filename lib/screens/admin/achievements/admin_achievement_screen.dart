import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/achievement_provider.dart';
import '../../../features/achievements/models/achievement_model.dart';
import '../../../constants/admin_design.dart';

class AdminAchievementScreen extends ConsumerStatefulWidget {
  const AdminAchievementScreen({super.key});

  @override
  ConsumerState<AdminAchievementScreen> createState() => _AdminAchievementScreenState();
}

class _AdminAchievementScreenState extends ConsumerState<AdminAchievementScreen> {

  void _showForm() {
    final namaCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final valueCtrl = TextEditingController();
    final poinCtrl = TextEditingController();
    final xpCtrl = TextEditingController();
    String kategori = 'umum';
    String requiredType = 'transaksi';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
          title: const Text('Tambah Pencapaian'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: namaCtrl, decoration: InputDecoration(labelText: 'Nama', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)))),
                const SizedBox(height: 8),
                TextField(controller: descCtrl, maxLines: 2, decoration: InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)))),
                const SizedBox(height: 8),
                DropdownButtonFormField(
                  value: kategori,
                  items: ['umum', 'transaksi', 'kunjungan', 'reward', 'referral', 'streak']
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) => setD(() => kategori = v ?? 'umum'),
                  decoration: InputDecoration(labelText: 'Kategori', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField(
                  value: requiredType,
                  items: ['transaksi', 'kunjungan', 'reward', 'referral', 'xp', 'streak']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setD(() => requiredType = v ?? 'transaksi'),
                  decoration: InputDecoration(labelText: 'Tipe Syarat', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: TextField(controller: valueCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Nilai Syarat', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: poinCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Reward Poin', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: xpCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Reward XP', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))))),
                ]),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (namaCtrl.text.isEmpty || valueCtrl.text.isEmpty) return;
                await ref.read(achievementServiceProvider).createAchievement(AchievementModel(
                  id: '',
                  nama: namaCtrl.text,
                  deskripsi: descCtrl.text,
                  kategori: kategori,
                  requiredValue: int.tryParse(valueCtrl.text) ?? 1,
                  requiredType: requiredType,
                  rewardPoin: int.tryParse(poinCtrl.text) ?? 0,
                  rewardXp: int.tryParse(xpCtrl.text) ?? 0,
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AdminStyle.primary, foregroundColor: Colors.white),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminStyle.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showForm,
        backgroundColor: AdminStyle.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AdminStyle.primary));
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_events_outlined, color: AdminStyle.muted, size: 60),
                SizedBox(height: 12),
                Text('Belum ada pencapaian', style: TextStyle(color: AdminStyle.muted)),
              ],
            ));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final aktif = d['aktif'] ?? true;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.emoji_events, color: AdminStyle.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(d['nama'] ?? '-', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600))),
                      Switch(value: aktif, activeColor: AdminStyle.primary, onChanged: (_) => ref.read(achievementServiceProvider).toggleAchievement(docs[i].id, aktif)),
                    ]),
                    Text(d['deskripsi'] ?? '', style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 13)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Text('${d['requiredType'] ?? '-'} >= ${d['requiredValue'] ?? 0}', style: GoogleFonts.poppins(fontSize: 12, color: AdminStyle.muted)),
                      const Spacer(),
                      Text('+${d['rewardPoin'] ?? 0} poin', style: const TextStyle(color: Colors.amber, fontSize: 12)),
                    ]),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Stream<QuerySnapshot> _getStream() {
    return FirebaseFirestore.instance.collection('achievements').orderBy('urutan', descending: false).snapshots();
  }
}
