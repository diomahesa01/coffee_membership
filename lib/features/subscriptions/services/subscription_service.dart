import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/subscription_model.dart';

class SubscriptionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  Stream<List<SubscriptionPlanModel>> getAllPlans() {
    return _firestore
        .collection('subscription_plans')
        .where('aktif', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => SubscriptionPlanModel.fromFirestore(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Stream<UserSubscriptionModel?> getMySubscription() {
    if (_uid.isEmpty) return Stream.value(null);
    return _firestore
        .collection('user_subscriptions')
        .where('userId', isEqualTo: _uid)
        .where('status', isEqualTo: 'active')
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isNotEmpty
            ? UserSubscriptionModel.fromFirestore(
                snap.docs.first.data() as Map<String, dynamic>, snap.docs.first.id)
            : null);
  }

  Future<void> subscribe(String planId) async {
    if (_uid.isEmpty) return;

    final planDoc =
        await _firestore.collection('subscription_plans').doc(planId).get();
    if (!planDoc.exists) return;
    final plan = SubscriptionPlanModel.fromFirestore(
        planDoc.data() as Map<String, dynamic>, planId);

    final existing = await _firestore
        .collection('user_subscriptions')
        .where('userId', isEqualTo: _uid)
        .where('status', isEqualTo: 'active')
        .limit(1)
        .get();

    final batch = _firestore.batch();

    if (existing.docs.isNotEmpty) {
      batch.update(
        _firestore.collection('user_subscriptions').doc(existing.docs.first.id),
        {
          'status': 'cancelled',
          'berakhir': FieldValue.serverTimestamp(),
        },
      );
    }

    final mulai = DateTime.now();
    final berakhir = mulai.add(Duration(days: plan.hargaBulanan > 0 ? 30 : 365));

    batch.set(
      _firestore.collection('user_subscriptions').doc(),
      {
        'userId': _uid,
        'planId': planId,
        'planNama': plan.nama,
        'status': 'active',
        'mulai': Timestamp.fromDate(mulai),
        'berakhir': Timestamp.fromDate(berakhir),
        'siklusTagihan': 30,
        'autoRenew': true,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );

    if (plan.poinBonus > 0) {
      batch.update(
        _firestore.collection('users').doc(_uid),
        {
          'poin': FieldValue.increment(plan.poinBonus),
        },
      );
    }

    await batch.commit();
  }

  Future<void> cancelSubscription() async {
    if (_uid.isEmpty) return;
    final existing = await _firestore
        .collection('user_subscriptions')
        .where('userId', isEqualTo: _uid)
        .where('status', isEqualTo: 'active')
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      await _firestore
          .collection('user_subscriptions')
          .doc(existing.docs.first.id)
          .update({
        'status': 'cancelled',
        'autoRenew': false,
        'berakhir': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> createPlan(SubscriptionPlanModel plan) async {
    await _firestore.collection('subscription_plans').add(plan.toFirestore());
  }

  Future<void> togglePlan(String id, bool aktif) async {
    await _firestore.collection('subscription_plans').doc(id).update({
      'aktif': !aktif,
    });
  }

  Future<void> deletePlan(String id) async {
    await _firestore.collection('subscription_plans').doc(id).delete();
  }
}
