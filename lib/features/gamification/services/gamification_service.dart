import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/gamification_model.dart';

class GamificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  Stream<int> getCurrentXp() {
    if (_uid.isEmpty) return Stream.value(0);
    return _firestore
        .collection('users')
        .doc(_uid)
        .snapshots()
        .map((doc) => (doc.data()?['xp'] ?? 0) as int);
  }

  Future<int> getTotalXp() async {
    if (_uid.isEmpty) return 0;
    final doc = await _firestore.collection('users').doc(_uid).get();
    return (doc.data()?['xp'] ?? 0) as int;
  }

  Future<void> addXp(int xp, String sumber, String deskripsi,
      {String referenceId = ''}) async {
    if (_uid.isEmpty || xp <= 0) return;
    final batch = _firestore.batch();
    final userRef = _firestore.collection('users').doc(_uid);

    batch.update(userRef, {
      'xp': FieldValue.increment(xp),
    });

    batch.set(
      _firestore.collection('xp_transactions').doc(),
      {
        'userId': _uid,
        'xp': xp,
        'sumber': sumber,
        'deskripsi': deskripsi,
        'referenceId': referenceId,
        'createdAt': FieldValue.serverTimestamp(),
      },
    );

    await batch.commit();
  }

  Stream<List<XpTransactionModel>> getXpHistory() {
    if (_uid.isEmpty) return Stream.value([]);
    return _firestore
        .collection('xp_transactions')
        .where('userId', isEqualTo: _uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => XpTransactionModel.fromFirestore(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Future<void> checkInDaily() async {
    if (_uid.isEmpty) return;
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);

    final existingStreaks = await _firestore
        .collection('daily_streaks')
        .where('userId', isEqualTo: _uid)
        .limit(1)
        .get();

    if (existingStreaks.docs.isNotEmpty) {
      final streakDoc = existingStreaks.docs.first;
      final data = streakDoc.data() as Map<String, dynamic>;
      final lastVisit = (data['lastVisitDate'] as Timestamp?)?.toDate();
      final currentStreak = data['currentStreak'] ?? 0;

      if (lastVisit != null) {
        final lastVisitStart =
            DateTime(lastVisit.year, lastVisit.month, lastVisit.day);
        final diff = todayStart.difference(lastVisitStart).inDays;

        if (diff == 0) return;

        int newStreak;
        if (diff == 1) {
          newStreak = (currentStreak as int) + 1;
        } else {
          newStreak = 1;
        }

        final longest = data['longestStreak'] ?? 0;
        final newLongest = newStreak > (longest as int) ? newStreak : longest;

        final xpBonus = newStreak * 10;

        await _firestore
            .collection('daily_streaks')
            .doc(streakDoc.id)
            .update({
          'currentStreak': newStreak,
          'longestStreak': newLongest,
          'lastVisitDate': Timestamp.fromDate(today),
          'visitDates':
              FieldValue.arrayUnion([Timestamp.fromDate(today)]),
        });

        await addXp(xpBonus, 'daily_streak', 'Check-in harian streak $newStreak');
      }
    } else {
      await _firestore.collection('daily_streaks').add({
        'userId': _uid,
        'currentStreak': 1,
        'longestStreak': 1,
        'lastVisitDate': Timestamp.fromDate(today),
        'visitDates': [Timestamp.fromDate(today)],
      });

      await addXp(10, 'daily_streak', 'Check-in harian pertama');
    }
  }

  Stream<StreakModel?> getCurrentStreak() {
    if (_uid.isEmpty) return Stream.value(null);
    return _firestore
        .collection('daily_streaks')
        .where('userId', isEqualTo: _uid)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isNotEmpty
            ? StreakModel.fromFirestore(
                snap.docs.first.data() as Map<String, dynamic>, snap.docs.first.id)
            : null);
  }

  Future<bool> hasCheckedInToday() async {
    if (_uid.isEmpty) return false;
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);

    final streaks = await _firestore
        .collection('daily_streaks')
        .where('userId', isEqualTo: _uid)
        .limit(1)
        .get();

    if (streaks.docs.isEmpty) return false;
    final lastVisit =
        (streaks.docs.first.data()['lastVisitDate'] as Timestamp?)?.toDate();
    if (lastVisit == null) return false;
    final lastVisitStart =
        DateTime(lastVisit.year, lastVisit.month, lastVisit.day);
    return todayStart.difference(lastVisitStart).inDays == 0;
  }
}
