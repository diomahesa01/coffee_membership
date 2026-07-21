import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/notification_provider.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text('Notifikasi'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: const NotificationView(),
    );
  }
}

class NotificationView extends ConsumerStatefulWidget {
  const NotificationView({super.key});

  @override
  ConsumerState<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends ConsumerState<NotificationView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationServiceProvider).tandaiSudahDibaca();
    });
  }

  IconData _ikonTipe(String tipe) {
    switch (tipe) {
      case 'promo': return Icons.local_offer;
      case 'challenge': return Icons.flag;
      case 'event': return Icons.event;
      case 'reward': return Icons.card_giftcard;
      case 'sistem': return Icons.settings;
      default: return Icons.campaign;
    }
  }

  Color _warnaTipe(String tipe) {
    switch (tipe) {
      case 'promo': return Colors.orange;
      case 'challenge': return Colors.purple;
      case 'event': return Colors.blue;
      case 'reward': return Colors.green;
      case 'sistem': return Colors.grey;
      default: return Colors.brown;
    }
  }

  String _formatWaktu(DateTime waktu) {
    final now = DateTime.now();
    final diff = now.difference(waktu);

    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';

    return '${waktu.day}/${waktu.month}/${waktu.year}';
  }

  @override
  Widget build(BuildContext context) {
    return ref.watch(notificationStreamProvider).when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: Colors.brown),
      ),
      error: (e, _) => const Center(
        child: Text('Gagal memuat notifikasi'),
      ),
      data: (snapshot) {
        final docs = snapshot.docs;

        if (docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_none,
                    color: Colors.grey, size: 70),
                SizedBox(height: 16),
                Text('Belum ada notifikasi',
                    style: TextStyle(
                        color: Colors.grey, fontSize: 16)),
                SizedBox(height: 8),
                Text('Notifikasi promo & event akan muncul di sini',
                    style: TextStyle(
                        color: Colors.grey, fontSize: 12)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final tipe = data['tipe'] ?? 'umum';
            final warna = _warnaTipe(tipe);
            final waktu = data['waktu'] != null
                ? (data['waktu'] as Timestamp).toDate()
                : DateTime.now();

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_ikonTipe(tipe), color: warna, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                data['judul'] ?? '-',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: warna.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                tipe.toUpperCase(),
                                style: TextStyle(
                                  color: warna,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data['isi'] ?? '-',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatWaktu(waktu),
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}