import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/user_service.dart';
import '../../models/user_model.dart';
import '../../models/reward_model.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen>
    with SingleTickerProviderStateMixin {
  final UserService _userService = UserService();
  late TabController _tabController;
  String _kategoriDipilih = 'Semua';

  final List<String> _kategori = [
    'Semua',
    'Minuman',
    'Makanan',
    'Diskon',
    'Merchandise',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _tukarReward(
    RewardModel reward,
    int poinUser,
  ) async {
    // Cek poin cukup
    if (poinUser < reward.poinDibutuhkan) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Poin tidak cukup! Butuh ${reward.poinDibutuhkan - poinUser} poin lagi',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Dialog konfirmasi
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Konfirmasi Penukaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.brown.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(Icons.redeem, color: Colors.brown, size: 40),
                  const SizedBox(height: 10),
                  Text(
                    reward.nama,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    reward.deskripsi,
                    style: const TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Poin digunakan:'),
                Text(
                  '${reward.poinDibutuhkan} Poin',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Sisa poin:'),
                Text(
                  '${poinUser - reward.poinDibutuhkan} Poin',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.brown,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Tukar Sekarang'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    // Proses penukaran
    try {
      await _userService.tukarReward(
        rewardId: reward.id,
        namaReward: reward.nama,
        poinDibutuhkan: reward.poinDibutuhkan,
      );

      // Dialog sukses
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            '🎉 Penukaran Berhasil!',
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 60),
              const SizedBox(height: 16),
              Text(
                reward.nama,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Tunjukkan bukti ini ke kasir untuk mendapatkan reward kamu!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Selesai'),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Minuman':
        return Icons.coffee;
      case 'Makanan':
        return Icons.fastfood;
      case 'Diskon':
        return Icons.local_offer;
      case 'Merchandise':
        return Icons.shopping_bag;
      default:
        return Icons.redeem;
    }
  }

  Color _warnaKategori(String kategori) {
    switch (kategori) {
      case 'Minuman':
        return Colors.brown;
      case 'Makanan':
        return Colors.orange;
      case 'Diskon':
        return Colors.green;
      case 'Merchandise':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text('Tukar Reward'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Reward Tersedia'),
            Tab(text: 'Riwayat Penukaran'),
          ],
        ),
      ),
      body: StreamBuilder<UserModel?>(
        stream: _userService.getUserStream(),
        builder: (context, userSnapshot) {
          final poinUser = userSnapshot.data?.poin ?? 0;

          return TabBarView(
            controller: _tabController,
            children: [

              /// TAB 1 — REWARD TERSEDIA
              Column(
                children: [

                  /// POIN USER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    color: Colors.brown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.stars, color: Colors.amber),
                        const SizedBox(width: 8),
                        Text(
                          'Poin kamu: $poinUser Poin',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// FILTER KATEGORI
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: _kategori.length,
                      itemBuilder: (context, index) {
                        final kat = _kategori[index];
                        final dipilih = kat == _kategoriDipilih;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _kategoriDipilih = kat),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: dipilih
                                  ? Colors.brown
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: dipilih
                                    ? Colors.brown
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              kat,
                              style: TextStyle(
                                color: dipilih
                                    ? Colors.white
                                    : Colors.grey,
                                fontWeight: dipilih
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  /// DAFTAR REWARD
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('rewards')
                          .where('tersedia', isEqualTo: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                                color: Colors.brown),
                          );
                        }

                        final semuaReward = snapshot.data?.docs
                                .map((doc) => RewardModel.fromFirestore(
                                    doc.data() as Map<String, dynamic>,
                                    doc.id))
                                .toList() ??
                            [];

                        final rewards = _kategoriDipilih == 'Semua'
                            ? semuaReward
                            : semuaReward
                                .where((r) =>
                                    r.kategori == _kategoriDipilih)
                                .toList();

                        if (rewards.isEmpty) {
                          return const Center(
                            child: Text(
                              'Tidak ada reward tersedia',
                              style: TextStyle(color: Colors.grey),
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: rewards.length,
                          itemBuilder: (context, index) {
                            final reward = rewards[index];
                            final bisaDitukar =
                                poinUser >= reward.poinDibutuhkan;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: bisaDitukar
                                    ? Border.all(
                                        color: Colors.brown.shade200)
                                    : null,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [

                                    /// IKON KATEGORI
                                    Container(
                                      width: 55,
                                      height: 55,
                                      decoration: BoxDecoration(
                                        color: _warnaKategori(
                                                reward.kategori)
                                            .withValues(alpha: 0.1),
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        _ikonKategori(reward.kategori),
                                        color: _warnaKategori(
                                            reward.kategori),
                                        size: 28,
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    /// INFO REWARD
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            reward.nama,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            reward.deskripsi,
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.stars,
                                                color: Colors.amber,
                                                size: 16,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${reward.poinDibutuhkan} Poin',
                                                style: TextStyle(
                                                  color: bisaDitukar
                                                      ? Colors.brown
                                                      : Colors.grey,
                                                  fontWeight:
                                                      FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(width: 8),

                                    /// TOMBOL TUKAR
                                    bisaDitukar
                                        ? ElevatedButton(
                                            onPressed: () => _tukarReward(
                                                reward, poinUser),
                                            style:
                                                ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  Colors.brown,
                                              foregroundColor:
                                                  Colors.white,
                                              shape:
                                                  RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10),
                                              ),
                                            ),
                                            child: const Text('Tukar'),
                                          )
                                        : Column(
                                            children: [
                                              const Icon(
                                                Icons.lock_outline,
                                                color: Colors.grey,
                                                size: 20,
                                              ),
                                              Text(
                                                'Kurang\n${reward.poinDibutuhkan - poinUser}',
                                                style: const TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 11,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),

              /// TAB 2 — RIWAYAT PENUKARAN
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: _userService.getRiwayatPenukaran(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child:
                          CircularProgressIndicator(color: Colors.brown),
                    );
                  }

                  final riwayat = snapshot.data ?? [];

                  if (riwayat.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.redeem, color: Colors.grey, size: 60),
                          SizedBox(height: 16),
                          Text(
                            'Belum ada penukaran reward',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: riwayat.length,
                    itemBuilder: (context, index) {
                      final data = riwayat[index];
                      final tanggal =
                          (data['tanggal'] as Timestamp?)?.toDate();
                      final tanggalStr = tanggal != null
                          ? '${tanggal.day}/${tanggal.month}/${tanggal.year}'
                          : '-';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 45,
                              height: 45,
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.redeem,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['namaReward'] ?? '-',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    tanggalStr,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '-${data['poinDigunakan']} Poin',
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    data['status'] ?? 'Berhasil',
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 11,
                                    ),
                                  ),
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
            ],
          );
        },
      ),
    );
  }
}