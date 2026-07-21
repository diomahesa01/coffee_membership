import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ============ STATISTIK ============
  Future<Map<String, dynamic>> getStatistik() async {
    final allUsers = await _firestore.collection('users').get();
    final members = await _firestore
        .collection('users')
        .where('isMember', isEqualTo: true)
        .get();
    final kasir = await _firestore
        .collection('users')
        .where('isKasir', isEqualTo: true)
        .get();

    int totalPoin = 0;
    for (final doc in members.docs) {
      totalPoin += (doc.data()['poin'] as int? ?? 0);
    }

    final now = DateTime.now();

    final promos = await _firestore.collection('promos').get();
    final promoAktif = promos.docs.where((doc) {
      final d = doc.data();
      if (!(d['aktif'] ?? false)) return false;
      final mulai = (d['tanggalMulai'] as Timestamp).toDate();
      final selesai = (d['tanggalSelesai'] as Timestamp).toDate();
      return now.isAfter(mulai) && now.isBefore(selesai);
    }).length;

    final challenges = await _firestore.collection('challenges').get();
    final challengeAktif = challenges.docs.where((doc) {
      final d = doc.data();
      if (!(d['aktif'] ?? false)) return false;
      final mulai = (d['tanggalMulai'] as Timestamp).toDate();
      final selesai = (d['tanggalSelesai'] as Timestamp).toDate();
      return now.isAfter(mulai) && now.isBefore(selesai);
    }).length;

    final rewards = await _firestore.collection('rewards').get();
    final notifs = await _firestore.collection('notifications').get();

    return {
      'totalAkun': allUsers.docs.length,
      'totalMember': members.docs.length,
      'totalKasir': kasir.docs.length,
      'totalPoin': totalPoin,
      'promoAktif': promoAktif,
      'challengeAktif': challengeAktif,
      'totalReward': rewards.docs.length,
      'totalNotif': notifs.docs.length,
    };
  }

  // ============ MEMBER ============
  Stream<QuerySnapshot> getAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> buatAkunMember({
    required String nama,
    required String email,
    required String password,
    required String noHp,
    required String level,
    required bool isMember,
  }) async {
    try {
      final result = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      await result.user?.updateDisplayName(nama);

      await _firestore.collection('users').doc(result.user!.uid).set({
        'nama': nama,
        'email': email,
        'noHp': noHp,
        'tanggalLahir': null,
        'poin': 0,
        'level': level,
        'totalTransaksi': 0,
        'kodeReferral': '',
        'totalReferral': 0,
        'isMember': isMember,
        'isKasir': false,
        'role': 'member',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> nonaktifkanMember(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'isMember': false,
      'isActive': false,
    });
  }

  Future<void> tambahPoinManual({
    required String uid,
    required int poin,
    required String keterangan,
  }) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    final poinSekarang = doc.data()?['poin'] ?? 0;
    await _firestore.collection('users').doc(uid).update({
      'poin': poinSekarang + poin,
    });
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('transaksi')
        .add({
      'nominal': 0,
      'poinDapat': poin,
      'tanggal': FieldValue.serverTimestamp(),
      'keterangan': 'Admin: $keterangan',
      'tipe': 'poin_masuk',
    });
  }

  Future<void> kurangiPoinManual({
    required String uid,
    required int poin,
    required String keterangan,
  }) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    final poinSekarang = doc.data()?['poin'] ?? 0;
    final poinBaru = (poinSekarang - poin).clamp(0, poinSekarang);
    await _firestore.collection('users').doc(uid).update({
      'poin': poinBaru,
    });
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('transaksi')
        .add({
      'nominal': 0,
      'poinDapat': -poin,
      'tanggal': FieldValue.serverTimestamp(),
      'keterangan': 'Admin: $keterangan',
      'tipe': 'poin_keluar',
    });
  }

  Stream<QuerySnapshot> getRiwayatPoin(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('transaksi')
        .orderBy('tanggal', descending: true)
        .snapshots();
  }

  // ============ PROMO ============
  Stream<QuerySnapshot> getPromos() {
    return _firestore
        .collection('promos')
        .orderBy('tanggalMulai', descending: true)
        .snapshots();
  }

  Future<void> tambahPromo({
    required String judul,
    required String deskripsi,
    required String kategori,
    required DateTime tanggalMulai,
    required DateTime tanggalSelesai,
    String syaratKetentuan = '',
  }) async {
    await _firestore.collection('promos').add({
      'judul': judul,
      'deskripsi': deskripsi,
      'kategori': kategori,
      'tanggalMulai': Timestamp.fromDate(tanggalMulai),
      'tanggalSelesai': Timestamp.fromDate(tanggalSelesai),
      'syaratKetentuan': syaratKetentuan,
      'aktif': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _firestore.collection('notifications').add({
      'judul': 'Promo Baru: $judul',
      'isi': deskripsi.length > 100 ? '${deskripsi.substring(0, 100)}...' : deskripsi,
      'tipe': 'Promo',
      'targetType': 'all_users',
      'status': 'terkirim',
      'sentAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': _auth.currentUser?.uid ?? 'system',
    });
  }

  Future<void> editPromo({
    required String id,
    required String judul,
    required String deskripsi,
    required String kategori,
    required DateTime tanggalMulai,
    required DateTime tanggalSelesai,
    String syaratKetentuan = '',
    required bool aktif,
  }) async {
    await _firestore.collection('promos').doc(id).update({
      'judul': judul,
      'deskripsi': deskripsi,
      'kategori': kategori,
      'tanggalMulai': Timestamp.fromDate(tanggalMulai),
      'tanggalSelesai': Timestamp.fromDate(tanggalSelesai),
      'syaratKetentuan': syaratKetentuan,
      'aktif': aktif,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> hapusPromo(String id) async {
    await _firestore.collection('promos').doc(id).delete();
  }

  Future<void> togglePromo(String id, bool aktif) async {
    await _firestore.collection('promos').doc(id).update({'aktif': !aktif});
  }

  // ============ CHALLENGE ============
  Stream<QuerySnapshot> getChallenges() {
    return _firestore
        .collection('challenges')
        .orderBy('tanggalMulai', descending: true)
        .snapshots();
  }

  Future<void> tambahChallenge({
    required String judul,
    required String deskripsi,
    required int targetTransaksi,
    required int bonusPoin,
    required DateTime tanggalMulai,
    required DateTime tanggalSelesai,
  }) async {
    await _firestore.collection('challenges').add({
      'judul': judul,
      'deskripsi': deskripsi,
      'targetTransaksi': targetTransaksi,
      'bonusPoin': bonusPoin,
      'tanggalMulai': Timestamp.fromDate(tanggalMulai),
      'tanggalSelesai': Timestamp.fromDate(tanggalSelesai),
      'aktif': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _firestore.collection('notifications').add({
      'judul': 'Challenge Baru: $judul',
      'isi': deskripsi.length > 100 ? '${deskripsi.substring(0, 100)}...' : deskripsi,
      'tipe': 'Challenge',
      'targetType': 'all_users',
      'status': 'terkirim',
      'sentAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': _auth.currentUser?.uid ?? 'system',
    });
  }

  Future<void> hapusChallenge(String id) async {
    await _firestore.collection('challenges').doc(id).delete();
  }

  Future<void> toggleChallenge(String id, bool aktif) async {
    await _firestore
        .collection('challenges')
        .doc(id)
        .update({'aktif': !aktif});
  }

  // ============ REWARD ============
  Stream<QuerySnapshot> getRewards() {
    return _firestore
        .collection('rewards')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> tambahReward({
    required String nama,
    required String deskripsi,
    required int poinDibutuhkan,
    required String kategori,
    int stock = 0,
    DateTime? tanggalMulai,
    DateTime? tanggalSelesai,
  }) async {
    final data = <String, dynamic>{
      'nama': nama,
      'deskripsi': deskripsi,
      'poinDibutuhkan': poinDibutuhkan,
      'kategori': kategori,
      'stock': stock,
      'tersedia': true,
      'jumlahDitukar': 0,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (tanggalMulai != null) {
      data['tanggalMulai'] = Timestamp.fromDate(tanggalMulai);
    }
    if (tanggalSelesai != null) {
      data['tanggalSelesai'] = Timestamp.fromDate(tanggalSelesai);
    }
    await _firestore.collection('rewards').add(data);
    if (stock > 0) {
      await _firestore.collection('notifications').add({
        'judul': 'Reward Baru: $nama',
        'isi': deskripsi.length > 100 ? '${deskripsi.substring(0, 100)}...' : deskripsi,
        'tipe': 'Reward',
        'targetType': 'all_users',
        'status': 'terkirim',
        'sentAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': _auth.currentUser?.uid ?? 'system',
      });
    }
  }

  Future<void> editReward({
    required String id,
    required String nama,
    required String deskripsi,
    required int poinDibutuhkan,
    required String kategori,
    required bool tersedia,
    int stock = 0,
    DateTime? tanggalMulai,
    DateTime? tanggalSelesai,
  }) async {
    final data = <String, dynamic>{
      'nama': nama,
      'deskripsi': deskripsi,
      'poinDibutuhkan': poinDibutuhkan,
      'kategori': kategori,
      'tersedia': tersedia,
      'stock': stock,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (tanggalMulai != null) {
      data['tanggalMulai'] = Timestamp.fromDate(tanggalMulai);
    } else {
      data['tanggalMulai'] = null;
    }
    if (tanggalSelesai != null) {
      data['tanggalSelesai'] = Timestamp.fromDate(tanggalSelesai);
    } else {
      data['tanggalSelesai'] = null;
    }
    await _firestore.collection('rewards').doc(id).update(data);
  }

  Future<void> hapusReward(String id) async {
    await _firestore.collection('rewards').doc(id).delete();
  }

  Future<void> toggleReward(String id, bool tersedia) async {
    await _firestore.collection('rewards').doc(id).update({'tersedia': !tersedia});
  }

  Stream<QuerySnapshot> getRiwayatPenukaran() {
    return _firestore
        .collection('reward_redemptions')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> logout() async => await _auth.signOut();

  // ============ NOTIFIKASI ============
  Stream<QuerySnapshot> getNotifikasiStream() {
    return _firestore
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> tambahNotifikasi({
    required String judul,
    required String isi,
    required String tipe,
    String targetType = 'all_users',
    String? targetTier,
    String? targetId,
    DateTime? jadwalKirim,
  }) async {
    final data = <String, dynamic>{
      'judul': judul,
      'isi': isi,
      'tipe': tipe,
      'targetType': targetType,
      'status': jadwalKirim != null ? 'terjadwal' : 'draft',
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': _auth.currentUser?.uid ?? 'admin',
      'jumlahPenerima': 0,
    };
    if (targetTier != null) data['targetTier'] = targetTier;
    if (targetId != null) data['targetId'] = targetId;
    if (jadwalKirim != null) data['sentAt'] = Timestamp.fromDate(jadwalKirim);
    await _firestore.collection('notifications').add(data);
  }

  Future<void> editNotifikasi({
    required String id,
    required String judul,
    required String isi,
    required String tipe,
    String targetType = 'all_users',
    String? targetTier,
    String? targetId,
  }) async {
    final data = <String, dynamic>{
      'judul': judul,
      'isi': isi,
      'tipe': tipe,
      'targetType': targetType,
    };
    if (targetTier != null) data['targetTier'] = targetTier;
    if (targetId != null) data['targetId'] = targetId;
    await _firestore.collection('notifications').doc(id).update(data);
  }

  Future<void> kirimNotifikasi(String id) async {
    final snapshot = await _firestore.collection('users').where('isMember', isEqualTo: true).get();
    await _firestore.collection('notifications').doc(id).update({
      'status': 'terkirim',
      'sentAt': FieldValue.serverTimestamp(),
      'jumlahPenerima': snapshot.docs.length,
    });
  }

  Future<void> hapusNotifikasi(String id) async {
    await _firestore.collection('notifications').doc(id).delete();
  }

  // ============ KASIR ============
  Future<void> buatAkunKasir({
    required String nama,
    required String email,
    required String password,
    String noHp = '',
  }) async {
    try {
      final result = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      await result.user?.updateDisplayName(nama);

      await _firestore.collection('users').doc(result.user!.uid).set({
        'nama': nama,
        'email': email,
        'noHp': noHp,
        'tanggalLahir': null,
        'poin': 0,
        'level': 'Bronze',
        'totalTransaksi': 0,
        'kodeReferral': '',
        'totalReferral': 0,
        'isMember': false,
        'isKasir': true,
        'isActive': true,
        'role': 'kasir',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw e.toString();
    }
  }

  Stream<QuerySnapshot> getAllKasirAccounts() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> editKasir({
    required String uid,
    required String nama,
    required String noHp,
  }) async {
    await _firestore.collection('users').doc(uid).update({
      'nama': nama,
      'noHp': noHp,
    });
  }

  Future<void> toggleKasir(String uid, bool aktif) async {
    await _firestore.collection('users').doc(uid).update({
      'isKasir': !aktif,
      'isActive': !aktif,
    });
  }

  Future<void> hapusKasir(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'isKasir': false,
      'isActive': false,
      'role': 'deleted_kasir',
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }
}