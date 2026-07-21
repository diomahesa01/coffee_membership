import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../providers/subscription_provider.dart';
import '../../../features/subscriptions/models/subscription_model.dart';
import '../../../constants/admin_design.dart';

class AdminSubscriptionScreen extends ConsumerStatefulWidget {
  const AdminSubscriptionScreen({super.key});

  @override
  ConsumerState<AdminSubscriptionScreen> createState() => _AdminSubscriptionScreenState();
}

class _AdminSubscriptionScreenState extends ConsumerState<AdminSubscriptionScreen> {

  void _showForm() {
    final namaCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final hargaCtrl = TextEditingController();
    final poinCtrl = TextEditingController();
    final benefitsCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminStyle.cardRadius)),
        title: const Text('Tambah Paket Langganan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: namaCtrl, decoration: InputDecoration(labelText: 'Nama Paket', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)))),
              const SizedBox(height: 8),
              TextField(controller: descCtrl, maxLines: 2, decoration: InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)))),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: hargaCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Harga/bulan', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: poinCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Bonus poin', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius))))),
              ]),
              const SizedBox(height: 8),
              TextField(controller: benefitsCtrl, maxLines: 3, decoration: InputDecoration(labelText: 'Benefit (pisahkan dengan koma)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminStyle.inputRadius)))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (namaCtrl.text.isEmpty) return;
              await ref.read(subscriptionServiceProvider).createPlan(SubscriptionPlanModel(
                id: '',
                nama: namaCtrl.text,
                deskripsi: descCtrl.text,
                hargaBulanan: int.tryParse(hargaCtrl.text) ?? 0,
                poinBonus: int.tryParse(poinCtrl.text) ?? 0,
                benefits: benefitsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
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
        icon: const Icon(Icons.add), label: const Text('Tambah Paket'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('subscription_plans').snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AdminStyle.primary));
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.card_membership_outlined, color: AdminStyle.muted, size: 60),
                SizedBox(height: 12),
                Text('Belum ada paket langganan', style: TextStyle(color: AdminStyle.muted)),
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
                      const Icon(Icons.card_membership, color: AdminStyle.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(d['nama'] ?? '-', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600))),
                      Switch(value: aktif, activeColor: AdminStyle.primary, onChanged: (_) => ref.read(subscriptionServiceProvider).togglePlan(docs[i].id, aktif)),
                    ]),
                    if ((d['deskripsi'] ?? '').isNotEmpty)
                      Text(d['deskripsi'], style: GoogleFonts.poppins(color: AdminStyle.muted, fontSize: 13)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Text('Rp ${d['hargaBulanan'] ?? 0}/bln', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      const Spacer(),
                      if ((d['poinBonus'] ?? 0) > 0)
                        Text('+${d['poinBonus']} poin', style: const TextStyle(color: Colors.amber)),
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
}
