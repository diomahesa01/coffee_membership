import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/admin_service.dart';

class AdminNotificationScreen extends StatefulWidget {
  const AdminNotificationScreen({super.key});

  @override
  State<AdminNotificationScreen> createState() =>
      _AdminNotificationScreenState();
}

class _AdminNotificationScreenState
    extends State<AdminNotificationScreen> {
  final AdminService _adminService = AdminService();

  final List<String> _tipeList = [
    'umum', 'promo', 'challenge', 'event', 'reward', 'sistem'
  ];

  String _formatWaktu(DateTime waktu) {
    return '${waktu.day}/${waktu.month}/${waktu.year} ${waktu.hour}:${waktu.minute.toString().padLeft(2, '0')}';
  }

  void _tampilkanFormNotif() {
    final judulController = TextEditingController();
    final isiController = TextEditingController();
    String tipe = 'umum';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Text('Kirim Notifikasi'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Panduan FCM
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: Colors.blue, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Notifikasi akan tampil di pusat notifikasi app. Untuk push notification real-time, gunakan Firebase Console.',
                          style: TextStyle(
                              color: Colors.blue, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: judulController,
                  decoration: InputDecoration(
                    labelText: 'Judul Notifikasi',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: isiController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Isi Notifikasi',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),

                DropdownButtonFormField<String>(
                  value: tipe,
                  decoration: InputDecoration(
                    labelText: 'Tipe',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  items: _tipeList
                      .map((t) => DropdownMenuItem(
                          value: t,
                          child: Text(t.toUpperCase())))
                      .toList(),
                  onChanged: (val) =>
                      setStateDialog(() => tipe = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                if (judulController.text.isEmpty ||
                    isiController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Judul dan isi harus diisi!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                await _adminService.kirimNotifikasi(
                  judul: judulController.text.trim(),
                  isi: isiController.text.trim(),
                  tipe: tipe,
                );

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('Notifikasi berhasil dikirim! ✅'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.send),
              label: const Text('Kirim'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tampilkanFormNotif,
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.send),
        label: const Text('Kirim Notifikasi'),
      ),
      body: Column(
        children: [

          /// PANDUAN FCM
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.brown.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.brown.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tips_and_updates,
                        color: Colors.brown, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Cara Kirim Push Notification Real-time',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.brown),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  '1. Buka Firebase Console\n'
                  '2. Pilih project coffee-membership\n'
                  '3. Klik "Messaging" di menu kiri\n'
                  '4. Klik "New campaign" → "Firebase Notification"\n'
                  '5. Isi judul & isi notifikasi\n'
                  '6. Target: Topic → pilih "all_members"\n'
                  '7. Klik "Send test message" atau "Send"',
                  style: TextStyle(fontSize: 12, color: Colors.brown),
                ),
              ],
            ),
          ),

          /// RIWAYAT NOTIFIKASI
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Riwayat Notifikasi Terkirim',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('notifications')
                  .orderBy('waktu', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: Colors.brown),
                  );
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(
                    child: Text('Belum ada notifikasi terkirim',
                        style: TextStyle(color: Colors.grey)),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data =
                        docs[index].data() as Map<String, dynamic>;
                    final waktu = data['waktu'] != null
                        ? (data['waktu'] as Timestamp).toDate()
                        : DateTime.now();
                    final aktif = data['aktif'] ?? true;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: aktif
                            ? Border.all(
                                color: Colors.green.shade100)
                            : null,
                      ),
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        data['judul'] ?? '-',
                                        style: const TextStyle(
                                            fontWeight:
                                                FontWeight.bold),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets
                                          .symmetric(
                                          horizontal: 8,
                                          vertical: 2),
                                      decoration: BoxDecoration(
                                        color: aktif
                                            ? Colors.green.shade50
                                            : Colors.grey.shade100,
                                        borderRadius:
                                            BorderRadius.circular(
                                                10),
                                      ),
                                      child: Text(
                                        aktif ? 'Aktif' : 'Nonaktif',
                                        style: TextStyle(
                                          color: aktif
                                              ? Colors.green
                                              : Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(data['isi'] ?? '-',
                                    style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12)),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets
                                          .symmetric(
                                          horizontal: 6,
                                          vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.brown.shade50,
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        (data['tipe'] ?? 'umum')
                                            .toUpperCase(),
                                        style: const TextStyle(
                                            color: Colors.brown,
                                            fontSize: 10),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _formatWaktu(waktu),
                                      style: TextStyle(
                                          color:
                                              Colors.grey.shade400,
                                          fontSize: 11),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton(
                            icon: const Icon(Icons.more_vert,
                                color: Colors.grey, size: 20),
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                child: Text(aktif
                                    ? 'Nonaktifkan'
                                    : 'Aktifkan'),
                                onTap: () async {
                                  await FirebaseFirestore.instance
                                      .collection('notifications')
                                      .doc(docs[index].id)
                                      .update({'aktif': !aktif});
                                },
                              ),
                              PopupMenuItem(
                                child: const Text('Hapus',
                                    style: TextStyle(
                                        color: Colors.red)),
                                onTap: () async {
                                  await FirebaseFirestore.instance
                                      .collection('notifications')
                                      .doc(docs[index].id)
                                      .delete();
                                },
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
          ),
        ],
      ),
    );
  }
}