import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../features/coffee_passport/models/passport_model.dart';
import '../../../providers/passport_provider.dart';
import '../../../constants/admin_design.dart';

class AdminOutletScreen extends ConsumerStatefulWidget {
  const AdminOutletScreen({super.key});

  @override
  ConsumerState<AdminOutletScreen> createState() => _AdminOutletScreenState();
}

class _AdminOutletScreenState extends ConsumerState<AdminOutletScreen> {

  void _showForm() {
    final namaCtrl = TextEditingController();
    final alamatCtrl = TextEditingController();
    final kotaCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
        title: const Text('Tambah Outlet'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: namaCtrl, decoration: InputDecoration(labelText: 'Nama Outlet', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)))),
              const SizedBox(height: 8),
              TextField(controller: alamatCtrl, decoration: InputDecoration(labelText: 'Alamat', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)))),
              const SizedBox(height: 8),
              TextField(controller: kotaCtrl, decoration: InputDecoration(labelText: 'Kota', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (namaCtrl.text.isEmpty) return;
              await ref.read(passportServiceProvider).createOutlet(OutletModel(
                id: '', nama: namaCtrl.text, alamat: alamatCtrl.text, kota: kotaCtrl.text,
              ));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AdminStyle.primary, foregroundColor: Colors.white),
            child: const Text('Simpan'),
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
        onPressed: _showForm, backgroundColor: AdminStyle.primary, foregroundColor: Colors.white,
        icon: const Icon(Icons.add), label: const Text('Tambah Outlet'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('outlets').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AdminStyle.primary));
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.store_outlined, color: AdminStyle.muted, size: 60),
                SizedBox(height: 12),
                Text('Belum ada outlet', style: TextStyle(color: AdminStyle.muted)),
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
                      const Icon(Icons.store, color: AdminStyle.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(d['nama'] ?? '-', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600))),
                      Switch(value: aktif, activeColor: AdminStyle.primary, onChanged: (_) => ref.read(passportServiceProvider).toggleOutlet(docs[i].id, aktif)),
                    ]),
                    if ((d['alamat'] ?? '').isNotEmpty)
                      Text(d['alamat'], style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 13)),
                    if ((d['kota'] ?? '').isNotEmpty)
                      Text(d['kota'], style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 12)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
