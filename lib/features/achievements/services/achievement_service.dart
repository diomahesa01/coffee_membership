import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/achievement_model.dart';

class AchievementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  Stream<List<AchievementModel>> getAllAchievements() {
    return _firestore
        .collection('achievements')
        .orderBy('urutan', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) =>
                AchievementModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Stream<List<UserAchievementModel>> getMyAchievements() {
    if (_uid.isEmpty) return Stream.value([]);
    return _firestore
        .collection('user_achievements')
        .where('userId', isEqualTo: _uid)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => UserAchievementModel.fromFirestore(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Future<void> checkAndUnlock(String requiredType, int currentValue) async {
    if (_uid.isEmpty) return;
    final achievements = await _firestore
        .collection('achievements')
        .where('requiredType', isEqualTo: requiredType)
        .where('aktif', isEqualTo: true)
        .get();

    for (final doc in achievements.docs) {
      final achievement =
          AchievementModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      if (currentValue < achievement.requiredValue) continue;

      final existing = await _firestore
          .collection('user_achievements')
          .where('achievementId', isEqualTo: achievement.id)
          .where('userId', isEqualTo: _uid)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        final existingData = existing.docs.first.data();
        if (existingData['unlocked'] == true) continue;
        await _firestore.collection('user_achievements').doc(existing.docs.first.id).update({
          'unlocked': true,
          'unlockedAt': FieldValue.serverTimestamp(),
          'progress': 1.0,
        });
      } else {
        await _firestore.collection('user_achievements').add({
          'achievementId': achievement.id,
          'userId': _uid,
          'unlocked': true,
          'unlockedAt': FieldValue.serverTimestamp(),
          'rewardClaimed': false,
          'progress': 1.0,
        });
      }

      await _grantReward(achievement);
    }
  }

  Future<void> _grantReward(AchievementModel achievement) async {
    final batch = _firestore.batch();
    final userRef = _firestore.collection('users').doc(_uid);

    batch.update(userRef, {
      'poin': FieldValue.increment(achievement.rewardPoin),
      'xp': FieldValue.increment(achievement.rewardXp),
    });

    await batch.commit();
  }

  Future<void> createAchievement(AchievementModel achievement) async {
    await _firestore.collection('achievements').add(achievement.toFirestore());
  }

  Future<void> toggleAchievement(String id, bool aktif) async {
    await _firestore.collection('achievements').doc(id).update({
      'aktif': !aktif,
    });
  }

  Future<void> deleteAchievement(String id) async {
    await _firestore.collection('achievements').doc(id).delete();
  }
}
