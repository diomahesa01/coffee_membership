import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/challenge_model.dart';

class ChallengeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  Stream<List<ChallengeModel>> getAllChallenges() {
    return _firestore
        .collection('challenges')
        .orderBy('tanggalMulai', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ChallengeModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ChallengeModel>> getActiveChallenges() {
    return _firestore
        .collection('challenges')
        .where('aktif', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ChallengeModel.fromFirestore(doc.data(), doc.id))
            .where((c) => c.sedangBerlangsung)
            .toList());
  }

  Stream<Map<String, ChallengeProgressModel>> getMyProgress() {
    if (_uid.isEmpty) return Stream.value({});
    return _firestore
        .collection('challenge_progress')
        .where('userId', isEqualTo: _uid)
        .snapshots()
        .map((snap) => {
              for (final doc in snap.docs)
                doc.data()['challengeId'] as String:
                    ChallengeProgressModel.fromFirestore(doc.data(), doc.id)
            });
  }

  Future<void> updateProgress(String challengeId, int increment) async {
    if (_uid.isEmpty) return;
    final existing = await _firestore
        .collection('challenge_progress')
        .where('challengeId', isEqualTo: challengeId)
        .where('userId', isEqualTo: _uid)
        .limit(1)
        .get();

    final challengeDoc =
        await _firestore.collection('challenges').doc(challengeId).get();
    if (!challengeDoc.exists) return;
    final challenge =
        ChallengeModel.fromFirestore(challengeDoc.data() as Map<String, dynamic>, challengeId);

    if (existing.docs.isNotEmpty) {
      final progressDoc = existing.docs.first;
      final currentProgress = progressDoc.data()['progressValue'] ?? 0;
      final newProgress = (currentProgress as int) + increment;
      final completed = newProgress >= challenge.targetTransaksi;

      await _firestore.collection('challenge_progress').doc(progressDoc.id).update({
        'progressValue': newProgress,
        'completed': completed,
        'completedAt': completed ? FieldValue.serverTimestamp() : null,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (completed && !(progressDoc.data()['rewardGranted'] ?? false)) {
        await _grantReward(challengeId, challenge);
        await _firestore.collection('challenge_progress').doc(progressDoc.id).update({
          'rewardGranted': true,
        });
      }
    } else {
      final completed = increment >= challenge.targetTransaksi;
      await _firestore.collection('challenge_progress').add({
        'challengeId': challengeId,
        'userId': _uid,
        'progressValue': increment,
        'completed': completed,
        'rewardGranted': false,
        'completedAt': completed ? FieldValue.serverTimestamp() : null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> _grantReward(String challengeId, ChallengeModel challenge) async {
    final batch = _firestore.batch();
    final userRef = _firestore.collection('users').doc(_uid);

    batch.update(userRef, {
      'poin': FieldValue.increment(challenge.bonusPoin),
      'xp': FieldValue.increment(challenge.bonusXp),
    });

    batch.set(
      _firestore.collection('point_transactions').doc(),
      {
        'userId': _uid,
        'type': 'challenge_bonus',
        'points': challenge.bonusPoin,
        'referenceId': challengeId,
        'description': 'Challenge selesai: ${challenge.judul}',
        'createdAt': FieldValue.serverTimestamp(),
      },
    );

    await batch.commit();
  }

  Future<void> createChallenge(ChallengeModel challenge) async {
    await _firestore.collection('challenges').add(challenge.toFirestore());
  }

  Future<void> updateChallenge(ChallengeModel challenge) async {
    await _firestore.collection('challenges').doc(challenge.id).update({
      'judul': challenge.judul,
      'deskripsi': challenge.deskripsi,
      'tipeChallenge': challenge.tipeChallenge,
      'targetTransaksi': challenge.targetTransaksi,
      'targetNominal': challenge.targetNominal,
      'bonusPoin': challenge.bonusPoin,
      'bonusXp': challenge.bonusXp,
      'tanggalMulai': Timestamp.fromDate(challenge.tanggalMulai),
      'tanggalSelesai': Timestamp.fromDate(challenge.tanggalSelesai),
      'aktif': challenge.aktif,
      'badgeIcon': challenge.badgeIcon,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleChallenge(String id, bool aktif) async {
    await _firestore.collection('challenges').doc(id).update({
      'aktif': !aktif,
    });
  }

  Future<void> deleteChallenge(String id) async {
    await _firestore.collection('challenges').doc(id).delete();
  }

  Future<int> getParticipantCount(String challengeId) async {
    final snapshot = await _firestore
        .collection('challenge_progress')
        .where('challengeId', isEqualTo: challengeId)
        .get();
    return snapshot.docs.length;
  }
}
