import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/firestore_keys.dart';

class KasirService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Cari member berdasarkan query (email / no HP / kode referral)
  Future<Map<String, dynamic>?> cariMember(String query) async {
    final q = query.trim();

    // Cari berdasarkan email
    var result = await _firestore
        .collection(FirestoreKeys.users)
        .where('email', isEqualTo: q)
        .where('isMember', isEqualTo: true)
        .limit(1)
        .get();

    if (result.docs.isNotEmpty) {
      return {'uid': result.docs.first.id, ...result.docs.first.data()};
    }

    // Cari berdasarkan No HP
    result = await _firestore
        .collection(FirestoreKeys.users)
        .where('noHp', isEqualTo: q)
        .where('isMember', isEqualTo: true)
        .limit(1)
        .get();

    if (result.docs.isNotEmpty) {
      return {'uid': result.docs.first.id, ...result.docs.first.data()};
    }

    // Cari berdasarkan kode referral
    result = await _firestore
        .collection(FirestoreKeys.users)
        .where('kodeReferral', isEqualTo: q.toUpperCase())
        .where('isMember', isEqualTo: true)
        .limit(1)
        .get();

    if (result.docs.isNotEmpty) {
      return {'uid': result.docs.first.id, ...result.docs.first.data()};
    }

    return null;
  }

  // Cari member berdasarkan UID (dari QR scan)
  Future<Map<String, dynamic>?> cariMemberByUid(String uid) async {
    final doc = await _firestore.collection(FirestoreKeys.users).doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    if (data['isMember'] != true) return null;
    return {'uid': uid, ...data};
  }

  // Proses transaksi member oleh kasir
  Future<Map<String, dynamic>> prosesTransaksi({
    required String memberUid,
    required List<Map<String, dynamic>> produk,
    required int subtotal,
    required int grandTotal,
    required String paymentMethod,
    required String keterangan,
  }) async {
    try {
      final kasirUid = _auth.currentUser?.uid;
      if (kasirUid == null) throw 'Kasir tidak ditemukan';

      // Ambil data member
      final memberDoc =
          await _firestore.collection(FirestoreKeys.users).doc(memberUid).get();
      final memberData = memberDoc.data()!;
      final poinSekarang = memberData['poin'] ?? 0;
      final totalTransaksiSekarang = memberData['totalTransaksi'] ?? 0;

      // Generate invoice
      final now = DateTime.now();
      final invoice =
          'INV/${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}/'
          '${kasirUid.substring(0, 4).toUpperCase()}'
          '/${now.millisecondsSinceEpoch.toString().substring(7)}';

      // Hitung poin: Rp 10.000 = 1 poin
      final poinDapat = (grandTotal / 10000).floor();
      final poinBaru = poinSekarang + poinDapat;
      final totalTransaksiBaru = totalTransaksiSekarang + grandTotal;

      // Hitung level baru
      String levelBaru = 'Bronze';
      if (totalTransaksiBaru >= 5000000) {
        levelBaru = 'Platinum';
      } else if (totalTransaksiBaru >= 2000000) {
        levelBaru = 'Gold';
      } else if (totalTransaksiBaru >= 500000) {
        levelBaru = 'Silver';
      }

      // Simpan ke koleksi transaksi (top-level)
      final txRef = _firestore.collection(FirestoreKeys.transactions).doc();
      final riwayatRef = _firestore
          .collection(FirestoreKeys.users)
          .doc(kasirUid)
          .collection('riwayatKasir')
          .doc();
      final pointRef = _firestore.collection(FirestoreKeys.pointTransactions).doc();
      final memberRef = _firestore.collection(FirestoreKeys.users).doc(memberUid);

      final batch = _firestore.batch();
      batch.set(txRef, {
        'invoice': invoice,
        'userId': memberUid,
        'cashierId': kasirUid,
        'subtotal': subtotal,
        'discount': 0,
        'tax': 0,
        'serviceCharge': 0,
        'grandTotal': grandTotal,
        'paymentMethod': paymentMethod,
        'paymentStatus': 'paid',
        'orderStatus': 'completed',
        'lineItems': produk,
        'earnedPoints': poinDapat,
        'membershipTierAtPurchase': memberData['level'] ?? 'Bronze',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.update(memberRef, {
        'poin': poinBaru,
        'totalTransaksi': totalTransaksiBaru,
        'level': levelBaru,
      });
      batch.set(riwayatRef, {
        'memberUid': memberUid,
        'namaMember': memberData['nama'] ?? '-',
        'transactionId': txRef.id,
        'invoice': invoice,
        'nominal': grandTotal,
        'poinDiberikan': poinDapat,
        'keterangan': keterangan.isEmpty ? 'Transaksi di kasir' : keterangan,
        'paymentMethod': paymentMethod,
        'tanggal': FieldValue.serverTimestamp(),
      });
      batch.set(pointRef, {
        'userId': memberUid,
        'type': 'earned',
        'points': poinDapat,
        'balanceBefore': poinSekarang,
        'balanceAfter': poinBaru,
        'referenceId': txRef.id,
        'description': 'Transaksi kasir: $invoice',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();

      return {
        'poinDapat': poinDapat,
        'poinBaru': poinBaru,
        'levelBaru': levelBaru,
        'naikLevel': levelBaru != memberData['level'],
        'invoice': invoice,
      };
    } catch (e) {
      throw e.toString();
    }
  }

  // Ambil riwayat transaksi kasir
  Stream<List<Map<String, dynamic>>> getRiwayatKasir() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection(FirestoreKeys.users)
        .doc(uid)
        .collection('riwayatKasir')
        .orderBy('tanggal', descending: true)
        .limit(30)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }

  // ── TODAY SUMMARY ────────────────────────────────────────────────────────
  Stream<Map<String, dynamic>> getTodaySummary() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value({});

    final startOfDay = DateTime.now();
    final start = DateTime(startOfDay.year, startOfDay.month, startOfDay.day);
    final end = start.add(const Duration(days: 1));

    return _firestore
        .collection(FirestoreKeys.users)
        .doc(uid)
        .collection('riwayatKasir')
        .where('tanggal', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('tanggal', isLessThan: Timestamp.fromDate(end))
        .snapshots()
        .map((snap) {
      int total = 0;
      int poin = 0;
      final memberSet = <String>{};
      for (final doc in snap.docs) {
        final data = doc.data();
        total += (data['nominal'] as num?)?.toInt() ?? 0;
        poin += (data['poinDiberikan'] as num?)?.toInt() ?? 0;
        final memberUid = data['memberUid'] as String?;
        if (memberUid != null) memberSet.add(memberUid);
      }
      return {
        'count': snap.docs.length,
        'total': total,
        'poin': poin,
        'memberCount': memberSet.length,
      };
    });
  }

  // ── ACTIVE SHIFT ──────────────────────────────────────────────────────────
  Stream<Map<String, dynamic>?> getActiveShift() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(null);

    return _firestore
        .collection(FirestoreKeys.users)
        .doc(uid)
        .collection('shifts')
        .where('status', isEqualTo: 'open')
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return {'id': snap.docs.first.id, ...snap.docs.first.data()};
    });
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Nama kasir
  String get namaKasir =>
      _auth.currentUser?.displayName ?? 'Kasir';
}