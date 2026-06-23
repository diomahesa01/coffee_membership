import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/promo_model.dart';
import '../models/challenge_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Ambil data user dari Firestore
  Future<UserModel?> getUserData() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return null;

      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return null;

      return UserModel.fromFirestore(doc.data()!, uid);
    } catch (e) {
      return null;
    }
  }

  // Stream data user (realtime)
  Stream<UserModel?> getUserStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(null);

    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc.data()!, uid);
    });
  }

  // Input transaksi + hitung poin otomatis + update challenge
  Future<Map<String, dynamic>> inputTransaksi({
    required int nominal,
    required String keterangan,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw 'User tidak ditemukan';

      final userDoc = await _firestore.collection('users').doc(uid).get();
      final userData = userDoc.data()!;
      final poinSekarang = userData['poin'] ?? 0;
      final totalTransaksiSekarang = userData['totalTransaksi'] ?? 0;

      final poinDapat = (nominal / 10000).floor();

      final poinBaru = poinSekarang + poinDapat;
      final totalTransaksiBaru = totalTransaksiSekarang + nominal;

      final levelBaru = UserModel.hitungLevel(totalTransaksiBaru);

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('transaksi')
          .add({
        'nominal': nominal,
        'poinDapat': poinDapat,
        'tanggal': FieldValue.serverTimestamp(),
        'keterangan': keterangan.isEmpty ? 'Pembelian produk' : keterangan,
      });

      await _firestore.collection('users').doc(uid).update({
        'poin': poinBaru,
        'totalTransaksi': totalTransaksiBaru,
        'level': levelBaru,
      });

      // ✅ Update progress challenge setelah transaksi
      final challengeSelesai = await _updateChallengeProgress(uid);

      return {
        'poinDapat': poinDapat,
        'poinBaru': poinBaru,
        'levelBaru': levelBaru,
        'naikLevel': levelBaru != userData['level'],
        'challengeSelesai': challengeSelesai,
      };
    } catch (e) {
      throw e.toString();
    }
  }

  // ✅ Update progress semua challenge aktif setelah transaksi
  Future<List<Map<String, dynamic>>> _updateChallengeProgress(
      String uid) async {
    final challengeYangSelesai = <Map<String, dynamic>>[];

    try {
      final now = DateTime.now();
      final challengeSnapshot =
          await _firestore.collection('challenges').get();

      for (final doc in challengeSnapshot.docs) {
        final data = doc.data();
        final aktif = data['aktif'] ?? false;
        if (!aktif) continue;

        final mulai = (data['tanggalMulai'] as Timestamp).toDate();
        final selesaiTanggal = (data['tanggalSelesai'] as Timestamp).toDate();

        // Lewati jika challenge belum mulai / sudah berakhir
        if (now.isBefore(mulai) || now.isAfter(selesaiTanggal)) continue;

        final challengeId = doc.id;
        final target = data['targetTransaksi'] ?? 5;
        final bonusPoin = data['bonusPoin'] ?? 0;
        final judul = data['judul'] ?? '';

        final progressRef = _firestore
            .collection('users')
            .doc(uid)
            .collection('challengeProgress')
            .doc(challengeId);

        final progressDoc = await progressRef.get();

        if (!progressDoc.exists) {
          // Progress pertama kali untuk challenge ini
          final progressBaru = 1;
          final sudahSelesai = progressBaru >= target;

          await progressRef.set({
            'challengeId': challengeId,
            'judulChallenge': judul,
            'progress': progressBaru,
            'target': target,
            'bonusPoin': bonusPoin,
            'selesai': sudahSelesai,
            'updatedAt': FieldValue.serverTimestamp(),
          });

          if (sudahSelesai) {
            await _tambahPoinBonus(uid, bonusPoin);
            challengeYangSelesai.add({'judul': judul, 'bonusPoin': bonusPoin});
          }
        } else {
          final progressData = progressDoc.data()!;
          final sudahSelesaiSebelumnya = progressData['selesai'] ?? false;

          // Skip jika sudah selesai sebelumnya (bonus tidak diberi 2x)
          if (sudahSelesaiSebelumnya) continue;

          final progressBaru = (progressData['progress'] ?? 0) + 1;
          final sudahSelesai = progressBaru >= target;

          await progressRef.update({
            'progress': progressBaru,
            'selesai': sudahSelesai,
            'updatedAt': FieldValue.serverTimestamp(),
          });

          if (sudahSelesai) {
            await _tambahPoinBonus(uid, bonusPoin);
            challengeYangSelesai.add({'judul': judul, 'bonusPoin': bonusPoin});
          }
        }
      }
    } catch (e) {
      // Jika gagal update challenge, transaksi utama tetap berhasil
    }

    return challengeYangSelesai;
  }

  Future<void> _tambahPoinBonus(String uid, int bonusPoin) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    final poinSekarang = userDoc.data()?['poin'] ?? 0;
    await _firestore.collection('users').doc(uid).update({
      'poin': poinSekarang + bonusPoin,
    });
  }

  // Ambil riwayat transaksi
  Stream<List<Map<String, dynamic>>> getRiwayatTransaksi() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('transaksi')
        .orderBy('tanggal', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }

  // Tukar reward
  Future<void> tukarReward({
    required String rewardId,
    required String namaReward,
    required int poinDibutuhkan,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw 'User tidak ditemukan';

      final userDoc = await _firestore.collection('users').doc(uid).get();
      final poinSekarang = userDoc.data()?['poin'] ?? 0;

      if (poinSekarang < poinDibutuhkan) {
        throw 'Poin tidak cukup!';
      }

      final poinBaru = poinSekarang - poinDibutuhkan;

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('penukaran')
          .add({
        'rewardId': rewardId,
        'namaReward': namaReward,
        'poinDigunakan': poinDibutuhkan,
        'tanggal': FieldValue.serverTimestamp(),
        'status': 'Berhasil',
      });

      await _firestore.collection('users').doc(uid).update({
        'poin': poinBaru,
      });
    } catch (e) {
      throw e.toString();
    }
  }

  // Ambil riwayat penukaran
  Stream<List<Map<String, dynamic>>> getRiwayatPenukaran() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('penukaran')
        .orderBy('tanggal', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }

  // Cek dan berikan birthday reward
  Future<Map<String, dynamic>?> cekBirthdayReward() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return null;

      final userDoc = await _firestore.collection('users').doc(uid).get();
      final userData = userDoc.data();
      if (userData == null) return null;

      final tanggalLahir = (userData['tanggalLahir'] as Timestamp).toDate();
      final sekarang = DateTime.now();

      final isUlangTahun = tanggalLahir.day == sekarang.day &&
          tanggalLahir.month == sekarang.month;

      if (!isUlangTahun) return null;

      final lastBirthdayYear = userData['lastBirthdayReward'] ?? 0;
      if (lastBirthdayYear == sekarang.year) return null;

      final poinSekarang = userData['poin'] ?? 0;
      final bonusPoin = 200;
      final poinBaru = poinSekarang + bonusPoin;

      await _firestore.collection('users').doc(uid).update({
        'poin': poinBaru,
        'lastBirthdayReward': sekarang.year,
      });

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('birthdayReward')
          .add({
        'bonusPoin': bonusPoin,
        'tahun': sekarang.year,
        'tanggal': FieldValue.serverTimestamp(),
      });

      return {
        'bonusPoin': bonusPoin,
        'poinBaru': poinBaru,
      };
    } catch (e) {
      return null;
    }
  }

  // Update profil user (nama & no HP)
  Future<void> updateProfile({
    required String nama,
    required String noHp,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw 'User tidak ditemukan';

      await _firestore.collection('users').doc(uid).update({
        'nama': nama,
        'noHp': noHp,
      });

      await _auth.currentUser?.updateDisplayName(nama);
    } catch (e) {
      throw e.toString();
    }
  }

  // Ambil semua promo (realtime)
  Stream<List<PromoModel>> getPromos() {
    return _firestore
        .collection('promos')
        .orderBy('tanggalMulai', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PromoModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  // Cek promo baru yang belum dilihat (untuk pop up)
  Future<Map<String, dynamic>?> cekPromoBaru() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return null;

      final promoSnapshot = await _firestore.collection('promos').get();
      if (promoSnapshot.docs.isEmpty) return null;

      final now = DateTime.now();

      final promoAktifList = promoSnapshot.docs.where((doc) {
        final data = doc.data();
        final aktif = data['aktif'] ?? false;
        if (!aktif) return false;
        final mulai = (data['tanggalMulai'] as Timestamp).toDate();
        final selesai = (data['tanggalSelesai'] as Timestamp).toDate();
        return now.isAfter(mulai) && now.isBefore(selesai);
      }).toList();

      if (promoAktifList.isEmpty) return null;

      promoAktifList.sort((a, b) {
        final mulaiA = (a.data()['tanggalMulai'] as Timestamp).toDate();
        final mulaiB = (b.data()['tanggalMulai'] as Timestamp).toDate();
        return mulaiB.compareTo(mulaiA);
      });

      final promoDoc = promoAktifList.first;
      final promoData = promoDoc.data();

      final userDoc = await _firestore.collection('users').doc(uid).get();
      final lastSeenId = userDoc.data()?['lastPromoSeenId'] ?? '';

      if (lastSeenId == promoDoc.id) return null;

      await _firestore.collection('users').doc(uid).update({
        'lastPromoSeenId': promoDoc.id,
      });

      return {
        'judul': promoData['judul'],
        'deskripsi': promoData['deskripsi'],
        'kategori': promoData['kategori'],
      };
    } catch (e) {
      return null;
    }
  }

  // ✅ Ambil semua challenge (realtime)
  Stream<List<ChallengeModel>> getChallenges() {
    return _firestore
        .collection('challenges')
        .orderBy('tanggalMulai', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChallengeModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  // ✅ Ambil progress semua challenge milik user (realtime)
  Stream<Map<String, Map<String, dynamic>>> getChallengeProgressMap() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value({});

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('challengeProgress')
        .snapshots()
        .map((snapshot) {
      final map = <String, Map<String, dynamic>>{};
      for (final doc in snapshot.docs) {
        map[doc.id] = doc.data();
      }
      return map;
    });
  }
}