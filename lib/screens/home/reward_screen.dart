import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/reward_model.dart';
import '../../models/user_model.dart';
import '../../providers/user_provider.dart';

class RewardScreen extends ConsumerStatefulWidget {
  const RewardScreen({super.key});

  @override
  ConsumerState<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends ConsumerState<RewardScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(userServiceProvider);
  }

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Voucher': return Icons.local_offer;
      case 'Produk Gratis': return Icons.coffee;
      case 'Diskon': return Icons.percent;
      case 'Merchandise': return Icons.shopping_bag;
      case 'Benefit Membership': return Icons.stars;
      default: return Icons.card_giftcard;
    }
  }

  Color _warnaKategori(String kategori) {
    switch (kategori) {
      case 'Voucher': return Colors.orange;
      case 'Produk Gratis': return Colors.brown;
      case 'Diskon': return Colors.green;
      case 'Merchandise': return Colors.purple;
      case 'Benefit Membership': return Colors.blue;
      default: return Colors.grey;
    }
  }

  Future<void> _tukarReward(RewardModel reward) async {
    final user = ref.read(currentUserStreamProvider).value;
    if (user == null) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Tukar ${reward.nama}'),
        content: Text('Anda akan menukar ${reward.poinDibutuhkan} poin untuk mendapatkan ${reward.nama}. Lanjutkan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.brown, foregroundColor: Colors.white),
            child: const Text('Tukar'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await ref.read(userServiceProvider).tukarReward(
        rewardId: reward.id,
        namaReward: reward.nama,
        poinDibutuhkan: reward.poinDibutuhkan,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${reward.nama} berhasil ditukar!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserStreamProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: Text('Reward & Tukar Poin', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.brown,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: userAsync.when(
        data: (user) => _buildBody(user),
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.brown)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text('Gagal memuat data', style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(UserModel? user) {
    final poin = user?.poin ?? 0;

    return Column(
      children: [
        _buildPoinCard(poin),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('rewards')
                .where('tersedia', isEqualTo: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.brown));
              }

              final docs = snapshot.data?.docs ?? [];
              final rewards = docs
                  .map((d) => RewardModel.fromFirestore(d.data() as Map<String, dynamic>, d.id))
                  .where((r) => r.isAktif)
                  .toList()
                ..sort((a, b) => a.poinDibutuhkan.compareTo(b.poinDibutuhkan));

              if (rewards.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.card_giftcard_outlined, color: Colors.grey.shade400, size: 60),
                      const SizedBox(height: 12),
                      Text('Belum ada reward tersedia', style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                itemCount: rewards.length,
                itemBuilder: (_, i) => _buildRewardCard(rewards[i], poin),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPoinCard(int poin) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.brown.shade700, Colors.brown.shade500]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.stars_rounded, color: Colors.amber, size: 36),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Poin Anda', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
              Text('$poin Poin', style: GoogleFonts.poppins(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
          const Spacer(),
          Text('Tukarkan', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildRewardCard(RewardModel reward, int poinUser) {
    final bisa = poinUser >= reward.poinDibutuhkan;
    final warna = _warnaKategori(reward.kategori);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetailReward(reward, poinUser),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: warna.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_ikonKategori(reward.kategori), color: warna, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(reward.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF5D4037))),
                    const SizedBox(height: 2),
                    Text(reward.deskripsi, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.stars, size: 14, color: Colors.amber.shade700),
                        const SizedBox(width: 4),
                        Text('${reward.poinDibutuhkan} Poin', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.brown)),
                        if (reward.stock > 0) ...[
                          const SizedBox(width: 12),
                          Icon(Icons.inventory, size: 13, color: Colors.grey.shade500),
                          const SizedBox(width: 3),
                          Text('Sisa ${reward.stock}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              bisa
                  ? ElevatedButton(
                      onPressed: () => _tukarReward(reward),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: const Text('Tukar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('${reward.poinDibutuhkan - poinUser}', style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetailReward(RewardModel reward, int poinUser) {
    final warna = _warnaKategori(reward.kategori);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        maxChildSize: 0.7,
        minChildSize: 0.35,
        expand: false,
        builder: (_, sc) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: ListView(
            controller: sc,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(_ikonKategori(reward.kategori), color: warna, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(reward.nama, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF5D4037))),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Aktif', style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _detailField('Deskripsi', reward.deskripsi),
              _detailField('Kategori', reward.kategori),
              _detailField('Poin Dibutuhkan', '${reward.poinDibutuhkan} Poin'),
              _detailField('Stock Tersedia', reward.stock.toString()),
              if (reward.tanggalMulai != null)
                _detailField('Tanggal Mulai', reward.tanggalMulai.toString().split(' ')[0]),
              if (reward.tanggalSelesai != null)
                _detailField('Tanggal Berakhir', reward.tanggalSelesai.toString().split(' ')[0]),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: poinUser >= reward.poinDibutuhkan ? () {
                    Navigator.pop(ctx);
                    _tukarReward(reward);
                  } : null,
                  icon: const Icon(Icons.redeem, size: 20),
                  label: Text(poinUser >= reward.poinDibutuhkan
                      ? 'Tukarkan (${reward.poinDibutuhkan} Poin)'
                      : 'Kurang ${reward.poinDibutuhkan - poinUser} Poin'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: poinUser >= reward.poinDibutuhkan ? Colors.brown : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))),
        ],
      ),
    );
  }
}
