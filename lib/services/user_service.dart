import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/transaksi_model.dart';
import '../models/promo_model.dart';
import '../models/reward_model.dart';
import '../features/challenges/models/challenge_model.dart';
import '../features/challenges/services/challenge_service.dart';
import '../features/gamification/services/gamification_service.dart';
import '../features/achievements/services/achievement_service.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ChallengeService _challengeService = ChallengeService();
  final GamificationService _gamificationService = GamificationService();
  final AchievementService _achievementService = AchievementService();

  String getCurrentUid() {
    return _auth.currentUser?.uid ?? '';
  }

  // --- FUNGSI RIWAYAT TRANSAKSI (SEMUA TRANSAKSI) ---
  Stream<List<TransaksiModel>> getRiwayatTransaksi(String uid) {
    return _firestore
        .collection('users').doc(uid).collection('transaksi')
        .orderBy('tanggal', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => TransaksiModel.fromFirestore(d.data(), d.id)).toList());
  }

  // --- FUNGSI BARU: KHUSUS RIWAYAT PESANAN MENU (BUG FIXED) ---
  // Fungsi ini menyaring data transaksi di sisi Dart agar hanya menampilkan pesanan menu (bukan Top Up)
  // Cara ini aman dari error 'Query memerlukan composite index' di Firestore.
  Stream<List<TransaksiModel>> getRiwayatPesananMenu(String uid) {
    return _firestore
        .collection('users').doc(uid).collection('transaksi')
        .orderBy('tanggal', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => TransaksiModel.fromFirestore(d.data(), d.id))
            .where((transaksi) => transaksi.tipe != 'Top Up') // Menyaring agar Top Up tidak ikut tampil
            .toList());
  }

  Future<void> topUpSaldo(int amount) async {
    final uid = getCurrentUid();
    await _firestore.collection('users').doc(uid).update({'saldo': FieldValue.increment(amount)});
    await _firestore.collection('users').doc(uid).collection('transaksi').add({
      'tipe': 'Top Up', 'nominal': amount, 'status': 'Berhasil', 'tanggal': FieldValue.serverTimestamp(),
    });
  }

  Stream<UserModel?> getUserStream([String? uid]) {
    final uidToUse = uid ?? getCurrentUid();
    if (uidToUse.isEmpty) return Stream.value(null);
    return _firestore.collection('users').doc(uidToUse).snapshots().map((d) => d.exists ? UserModel.fromFirestore(d.data()!, d.id) : null);
  }

  // --- FUNGSI BARU: PROSES CHECKOUT PESANAN & TAMBAH POIN OTOMATIS (FIXED) ---
  Future<void> processOrder({
    required List<Map<String, dynamic>> items,
    required int totalHarga,
    required int totalPoin,
    required String tipePesanan,
    required String metodePembayaran,
  }) async {
    final uid = getCurrentUid();
    if (uid.isEmpty) return;

    final userRef = _firestore.collection('users').doc(uid);

    // Ambil data user terkini untuk menghitung totalTransaksi & level
    final userDoc = await userRef.get();
    final userData = userDoc.data() ?? {};
    final totalTransaksiSekarang = userData['totalTransaksi'] ?? 0;

    // Logika Fallback: Jika totalPoin dari UI bernilai 0, poin dihitung otomatis (misal: Kelipatan Rp1.000 = 1 Poin)
    final poinDapat = totalPoin > 0 ? totalPoin : (totalHarga / 1000).floor();
    final totalTransaksiBaru = totalTransaksiSekarang + totalHarga;
    final levelBaru = UserModel.hitungLevel(totalTransaksiBaru);

    final batch = _firestore.batch();
    final transaksiRef = userRef.collection('transaksi').doc();

    // 1. Tambahkan data transaksi ke subkoleksi 'transaksi' milik user
    batch.set(transaksiRef, {
      'tipe': 'Pesanan Menu', // Diganti dari 'Top Up' agar masuk filter riwayat pesanan
      'nominal': totalHarga,
      'status': 'Berhasil',
      'tanggal': FieldValue.serverTimestamp(),
      'items': items,
      'tipePesanan': tipePesanan,
      'metodePembayaran': metodePembayaran,
      'poin': poinDapat,
      'keterangan': 'Pembelian Menu',
    });

    // 2. Update poin, totalTransaksi, dan level user
    batch.update(userRef, {
      'poin': FieldValue.increment(poinDapat),
      'totalTransaksi': totalTransaksiBaru,
      'level': levelBaru,
    });

    // Eksekusi semua perintah secara bersamaan (Atomic)
    await batch.commit();

    // Update progress challenge untuk tipe purchase_count
    try {
      final challenges = await _challengeService.getAllChallenges().first;
      for (final challenge in challenges) {
        if (challenge.tipeChallenge == 'purchase_count' &&
            challenge.sedangBerlangsung) {
          await _challengeService.updateProgress(challenge.id, 1);
        }
      }
    } catch (_) {}
  }

  Future<void> tukarReward({required String rewardId, required String namaReward, required int poinDibutuhkan}) async {
    final uid = getCurrentUid();
    if (uid.isEmpty) throw 'User tidak terautentikasi';

    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists) throw 'Data user tidak ditemukan';

    final userData = userDoc.data()!;
    final poinSekarang = userData['poin'] ?? 0;

    if (poinSekarang < poinDibutuhkan) {
      throw 'Poin tidak mencukupi. Poin Anda: $poinSekarang, butuh: $poinDibutuhkan';
    }

    final rewardDoc = await _firestore.collection('rewards').doc(rewardId).get();
    if (!rewardDoc.exists) throw 'Reward tidak ditemukan';

    final rewardData = rewardDoc.data()!;
    final tersedia = rewardData['tersedia'] ?? true;
    final stock = rewardData['stock'] ?? 0;

    if (!tersedia) throw 'Reward sedang tidak tersedia';
    if (stock <= 0) throw 'Stock reward habis';

    if (rewardData['tanggalMulai'] != null) {
      final mulai = (rewardData['tanggalMulai'] as Timestamp).toDate();
      if (DateTime.now().isBefore(mulai)) throw 'Reward belum dimulai';
    }
    if (rewardData['tanggalSelesai'] != null) {
      final selesai = (rewardData['tanggalSelesai'] as Timestamp).toDate();
      if (DateTime.now().isAfter(selesai)) throw 'Periode reward sudah berakhir';
    }

    final batch = _firestore.batch();

    batch.update(userDoc.reference, {
      'poin': FieldValue.increment(-poinDibutuhkan),
    });

    batch.update(rewardDoc.reference, {
      'stock': FieldValue.increment(-1),
      'jumlahDitukar': FieldValue.increment(1),
    });

    final redemptionRef = _firestore.collection('reward_redemptions').doc();
    batch.set(redemptionRef, {
      'userId': uid,
      'rewardId': rewardId,
      'namaReward': namaReward,
      'poinDipakai': poinDibutuhkan,
      'status': 'berhasil',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> updateProfile({required String nama, required String noHp}) async {}
  
  Future<Map<String, dynamic>?> cekBirthdayReward() async {
    final uid = getCurrentUid();
    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists) return null;

    final userData = userDoc.data()!;
    final tanggalLahir = userData['tanggalLahir']?.toDate();
    if (tanggalLahir == null) return null;

    final now = DateTime.now();
    if (tanggalLahir.month == now.month && tanggalLahir.day == now.day) {
      final lastClaimed = userData['lastBirthdayClaimed']?.toDate();
      if (lastClaimed != null && lastClaimed.year == now.year) {
        return null;
      }

      const bonusPoin = 100;
      await _firestore.collection('users').doc(uid).update({
        'poin': FieldValue.increment(bonusPoin),
        'lastBirthdayClaimed': FieldValue.serverTimestamp(),
      });

      return {'bonusPoin': 100, 'poinBaru': 500};
    }
    return null;
  }

  Future<Map<String, dynamic>?> cekPromoBaru() async {
    final now = DateTime.now();
    final sevenDaysLater = now.add(const Duration(days: 7));
    final snapshot = await _firestore
        .collection('promos')
        .where('aktif', isEqualTo: true)
        .where('tanggalMulai', isGreaterThan: Timestamp.fromDate(now))
        .where('tanggalMulai', isLessThan: Timestamp.fromDate(sevenDaysLater))
        .limit(1)
        .get();
    if (snapshot.docs.isNotEmpty) {
      final data = snapshot.docs.first.data();
      return {'judul': data['judul'] ?? 'Promo Baru'};
    }
    return null;
  }
  
  Stream<List<RedemptionModel>> getRiwayatPenukaran() {
    final uid = getCurrentUid();
    if (uid.isEmpty) return Stream.value([]);
    return _firestore
        .collection('reward_redemptions')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => RedemptionModel.fromFirestore(d.data(), d.id))
            .toList());
  }
  Stream<List<PromoModel>> getPromos() {
    return _firestore
        .collection('promos')
        .where('aktif', isEqualTo: true)
        .orderBy('tanggalMulai', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PromoModel.fromFirestore(doc.data(), doc.id)).toList());
  }
  Stream<List<ChallengeModel>> getChallenges() {
    return _challengeService.getAllChallenges();
  }

  Stream<Map<String, Map<String, dynamic>>> getChallengeProgressMap() {
    return _challengeService.getMyProgress().map((progressMap) {
      return progressMap.map((key, value) => MapEntry(key, {
        'progress': value.progressValue,
        'selesai': value.completed,
      }));
    });
  }

  Future<void> checkInDaily() => _gamificationService.checkInDaily();

  Future<void> checkAchievements(String type, int value) =>
      _achievementService.checkAndUnlock(type, value);
}