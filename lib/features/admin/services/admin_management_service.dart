import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../utils/logger.dart';

class AdminManagementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<QuerySnapshot> getAllUsers() {
    return _firestore.collection('users').orderBy('createdAt', descending: true).snapshots();
  }

  Stream<QuerySnapshot> searchUsers(String query) {
    return _firestore
        .collection('users')
        .orderBy('nama')
        .startAt([query]).endAt(['$query\uf8ff'])
        .snapshots();
  }

  Future<Map<String, dynamic>> getUserDetail(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) throw 'User tidak ditemukan';
    return {'uid': uid, ...doc.data()!};
  }

  Future<void> updateUserMembership(String uid, {
    required String level,
    int? poin,
    bool? isMember,
  }) async {
    final data = <String, dynamic>{};
    if (level.isNotEmpty) data['level'] = level;
    if (poin != null) data['poin'] = poin;
    if (isMember != null) data['isMember'] = isMember;
    data['updatedAt'] = FieldValue.serverTimestamp();

    await _firestore.collection('users').doc(uid).update(data);

    await _firestore.collection('audit_logs').add({
      'action': 'update_membership',
      'targetUid': uid,
      'adminUid': _auth.currentUser?.uid,
      'changes': data,
      'timestamp': FieldValue.serverTimestamp(),
    });

    Logger.info('Membership updated for user $uid');
  }

  Stream<QuerySnapshot> getAllTransactions() {
    return _firestore.collection('transactions').orderBy('createdAt', descending: true).limit(100).snapshots();
  }

  Stream<QuerySnapshot> getUserTransactions(String uid) {
    return _firestore
        .collection('transactions')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<Map<String, dynamic>> getTransactionStats() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startOfMonth = DateTime(now.year, now.month, 1);

    final todaySnap = await _firestore
        .collection('transactions')
        .where('createdAt', isGreaterThanOrEqualTo: startOfDay)
        .get();

    final monthSnap = await _firestore
        .collection('transactions')
        .where('createdAt', isGreaterThanOrEqualTo: startOfMonth)
        .get();

    int todayRevenue = 0;
    for (final doc in todaySnap.docs) {
      todayRevenue += (doc.data()['grandTotal'] ?? 0) as int;
    }

    int monthRevenue = 0;
    for (final doc in monthSnap.docs) {
      monthRevenue += (doc.data()['grandTotal'] ?? 0) as int;
    }

    return {
      'todayTransactions': todaySnap.docs.length,
      'todayRevenue': todayRevenue,
      'monthTransactions': monthSnap.docs.length,
      'monthRevenue': monthRevenue,
    };
  }

  Stream<QuerySnapshot> getAllRewards() {
    return _firestore.collection('rewards').snapshots();
  }

  Future<void> createReward(Map<String, dynamic> data) async {
    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('rewards').add(data);
    Logger.info('Reward created');
  }

  Future<void> updateReward(String id, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('rewards').doc(id).update(data);
  }

  Future<void> deleteReward(String id) async {
    await _firestore.collection('rewards').doc(id).update({
      'isDeleted': true,
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleRewardStatus(String id, bool available) async {
    await _firestore.collection('rewards').doc(id).update({'tersedia': available});
  }

  Stream<QuerySnapshot> getRedemptionHistory() {
    return _firestore.collection('reward_redemptions').orderBy('createdAt', descending: true).limit(50).snapshots();
  }
}
