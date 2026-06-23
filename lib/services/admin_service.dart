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

    int totalPoin = 0;
    int totalTransaksi = 0;
    for (final doc in members.docs) {
      totalPoin += (doc.data()['poin'] as int? ?? 0);
      totalTransaksi += (doc.data()['totalTransaksi'] as int? ?? 0);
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

    return {
      'totalAkun': allUsers.docs.length,
      'totalMember': members.docs.length,
      'totalPoin': totalPoin,
      'totalTransaksi': totalTransaksi,
      'promoAktif': promoAktif,
      'challengeAktif': challengeAktif,
    };
  }

  // ============ MEMBER ============
  Stream<QuerySnapshot> getAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots();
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
    });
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
  }) async {
    await _firestore.collection('promos').add({
      'judul': judul,
      'deskripsi': deskripsi,
      'kategori': kategori,
      'tanggalMulai': Timestamp.fromDate(tanggalMulai),
      'tanggalSelesai': Timestamp.fromDate(tanggalSelesai),
      'aktif': true,
      'createdAt': FieldValue.serverTimestamp(),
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
    return _firestore.collection('rewards').snapshots();
  }

  Future<void> tambahReward({
    required String nama,
    required String deskripsi,
    required int poinDibutuhkan,
    required String kategori,
  }) async {
    await _firestore.collection('rewards').add({
      'nama': nama,
      'deskripsi': deskripsi,
      'poinDibutuhkan': poinDibutuhkan,
      'kategori': kategori,
      'tersedia': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> hapusReward(String id) async {
    await _firestore.collection('rewards').doc(id).delete();
  }

  Future<void> toggleReward(String id, bool tersedia) async {
    await _firestore.collection('rewards').doc(id).update({'tersedia': !tersedia});
  }

  Future<void> logout() async => await _auth.signOut();

  // ============ NOTIFIKASI ============
Future<void> kirimNotifikasi({
  required String judul,
  required String isi,
  required String tipe,
}) async {
  await _firestore.collection('notifications').add({
    'judul': judul,
    'isi': isi,
    'tipe': tipe,
    'aktif': true,
    'waktu': FieldValue.serverTimestamp(),
    'createdBy': _auth.currentUser?.uid ?? 'admin',
  });
}
}