import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/admin_service.dart';

class AdminRewardScreen extends StatefulWidget {
  const AdminRewardScreen({super.key});

  @override
  State<AdminRewardScreen> createState() => _AdminRewardScreenState();
}

class _AdminRewardScreenState extends State<AdminRewardScreen> {
  final AdminService _adminService = AdminService();
  final List<String> _kategoriList = ['Minuman', 'Makanan', 'Diskon', 'Merchandise'];

  void _tampilkanFormReward() {
    final namaController = TextEditingController();
    final deskripsiController = TextEditingController();
    final poinController = TextEditingController();
    String kategori = 'Minuman';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Tambah Reward Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: InputDecoration(
                    labelText: 'Nama Reward',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deskripsiController,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: poinController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Poin Dibutuhkan',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    prefixIcon: const Icon(Icons.stars, color: Colors.amber),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: kategori,
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  items: _kategoriList.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                  onChanged: (val) => setStateDialog(() => kategori = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (namaController.text.isEmpty || poinController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lengkapi semua field!'), backgroundColor: Colors.red),
                  );
                  return;
                }
                await _adminService.tambahReward(
                  nama: namaController.text,
                  deskripsi: deskripsiController.text,
                  poinDibutuhkan: int.tryParse(poinController.text) ?? 0,
                  kategori: kategori,
                );
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reward berhasil ditambahkan! ✅'), backgroundColor: Colors.green),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.brown, foregroundColor: Colors.white),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Minuman': return Icons.coffee;
      case 'Makanan': return Icons.fastfood;
      case 'Diskon': return Icons.local_offer;
      case 'Merchandise': return Icons.shopping_bag;
      default: return Icons.redeem;
    }
  }

  Color _warnaKategori(String kategori) {
    switch (kategori) {
      case 'Minuman': return Colors.brown;
      case 'Makanan': return Colors.orange;
      case 'Diskon': return Colors.green;
      case 'Merchandise': return Colors.purple;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tampilkanFormReward,
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Reward'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _adminService.getRewards(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.brown));
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.card_giftcard_outlined, color: Colors.grey, size: 60),
                  SizedBox(height: 12),
                  Text('Belum ada reward', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final tersedia = data['tersedia'] ?? true;
              final kategori = data['kategori'] ?? 'Lainnya';
              final warna = _warnaKategori(kategori);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: tersedia ? Border.all(color: Colors.brown.shade100) : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: warna.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(_ikonKategori(kategori), color: warna),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data['nama'] ?? '-',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(data['deskripsi'] ?? '-',
                              style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.stars, size: 14, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text('${data['poinDibutuhkan'] ?? 0} Poin',
                                  style: const TextStyle(color: Colors.brown, fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Switch(
                          value: tersedia,
                          activeColor: Colors.brown,
                          onChanged: (_) => _adminService.toggleReward(doc.id, tersedia),
                        ),
                        const Text('Tersedia', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () async {
                            final konfirmasi = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Hapus Reward'),
                                content: Text('Hapus "${data['nama']}"?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
                                ],
                              ),
                            );
                            if (konfirmasi == true) await _adminService.hapusReward(doc.id);
                          },
                          child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        ),
                      ],
                    ),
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