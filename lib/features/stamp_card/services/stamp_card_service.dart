import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/stamp_card_model.dart';
import '../../../utils/logger.dart';

class StampCardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<StampCardModel?> getStampCard() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(null);

    return _firestore
        .collection('stamp_cards')
        .where('userId', isEqualTo: uid)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return StampCardModel.fromFirestore(snap.docs.first.data(), snap.docs.first.id);
    });
  }

  Future<void> addStamp() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw 'User tidak ditemukan';

    final snap = await _firestore
        .collection('stamp_cards')
        .where('userId', isEqualTo: uid)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) {
      await _firestore.collection('stamp_cards').add({
        'userId': uid,
        'totalStamps': 1,
        'maxStamps': 8,
        'currentStamps': 1,
        'freeRewardClaimed': 0,
        'lastStampAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      final doc = snap.docs.first;
      final data = doc.data();
      final currentStamps = data['currentStamps'] ?? 0;
      final totalStamps = data['totalStamps'] ?? 0;

      if (currentStamps >= 8) {
        throw 'Kartu sudah penuh, klaim reward terlebih dahulu';
      }

      await _firestore.collection('stamp_cards').doc(doc.id).update({
        'currentStamps': currentStamps + 1,
        'totalStamps': totalStamps + 1,
        'lastStampAt': FieldValue.serverTimestamp(),
      });
    }

    Logger.info('Stamp added for user $uid');
  }

  Future<void> claimFreeReward() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw 'User tidak ditemukan';

    final snap = await _firestore
        .collection('stamp_cards')
        .where('userId', isEqualTo: uid)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) throw 'Kartu stamp tidak ditemukan';

    final doc = snap.docs.first;
    final data = doc.data();
    final currentStamps = data['currentStamps'] ?? 0;

    if (currentStamps < 8) throw 'Kartu belum penuh';

    await _firestore.collection('stamp_cards').doc(doc.id).update({
      'currentStamps': 0,
      'freeRewardClaimed': FieldValue.increment(1),
      'lastStampAt': FieldValue.serverTimestamp(),
    });

    Logger.info('Free reward claimed for user $uid');
  }

  Future<void> initializeIfNotExists() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final snap = await _firestore
        .collection('stamp_cards')
        .where('userId', isEqualTo: uid)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) {
      await _firestore.collection('stamp_cards').add({
        'userId': uid,
        'totalStamps': 0,
        'maxStamps': 8,
        'currentStamps': 0,
        'freeRewardClaimed': 0,
        'lastStampAt': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
