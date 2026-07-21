import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/loyalty_tier_model.dart';
import '../../../utils/logger.dart';

class LoyaltyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  LoyaltyTierModel getCurrentTier(int totalSpending) {
    return LoyaltyTierModel.getTier(totalSpending);
  }

  Future<void> evaluateAndUpdateTier() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return;

    final totalSpending = doc.data()?['totalTransaksi'] ?? 0;
    final currentTier = doc.data()?['level'] ?? 'Bronze';
    final newTier = LoyaltyTierModel.getTier(totalSpending).name;

    if (currentTier != newTier) {
      await _firestore.collection('users').doc(uid).update({
        'level': newTier,
        'levelUpdatedAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('membership_history').add({
        'userId': uid,
        'oldTier': currentTier,
        'newTier': newTier,
        'totalSpending': totalSpending,
        'changedAt': FieldValue.serverTimestamp(),
      });

      Logger.info('Tier upgraded: $currentTier -> $newTier for user $uid');
    }
  }

  Future<void> evaluateAndUpdateTierForUser(String uid, int totalSpending) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return;

    final currentTier = doc.data()?['level'] ?? 'Bronze';
    final newTier = LoyaltyTierModel.getTier(totalSpending).name;

    if (currentTier != newTier) {
      await _firestore.collection('users').doc(uid).update({
        'level': newTier,
        'levelUpdatedAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('membership_history').add({
        'userId': uid,
        'oldTier': currentTier,
        'newTier': newTier,
        'totalSpending': totalSpending,
        'changedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
