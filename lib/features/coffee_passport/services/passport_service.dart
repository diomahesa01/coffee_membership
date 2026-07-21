import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/passport_model.dart';

class PassportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  Stream<List<OutletModel>> getAllOutlets() {
    return _firestore
        .collection('outlets')
        .where('aktif', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) =>
                OutletModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Stream<List<PassportVisitModel>> getMyVisits() {
    if (_uid.isEmpty) return Stream.value([]);
    return _firestore
        .collection('passport_visits')
        .where('userId', isEqualTo: _uid)
        .orderBy('visitedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => PassportVisitModel.fromFirestore(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Future<int> getVisitedOutletCount() async {
    if (_uid.isEmpty) return 0;
    final snap = await _firestore
        .collection('passport_visits')
        .where('userId', isEqualTo: _uid)
        .where('stamped', isEqualTo: true)
        .get();
    return snap.docs.length;
  }

  Future<void> stampVisit(String outletId, String outletNama) async {
    if (_uid.isEmpty) return;

    final existing = await _firestore
        .collection('passport_visits')
        .where('userId', isEqualTo: _uid)
        .where('outletId', isEqualTo: outletId)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) return;

    await _firestore.collection('passport_visits').add({
      'userId': _uid,
      'outletId': outletId,
      'outletNama': outletNama,
      'visitedAt': FieldValue.serverTimestamp(),
      'stamped': true,
      'notes': '',
    });
  }

  Future<void> createOutlet(OutletModel outlet) async {
    await _firestore.collection('outlets').add(outlet.toFirestore());
  }

  Future<void> toggleOutlet(String id, bool aktif) async {
    await _firestore.collection('outlets').doc(id).update({
      'aktif': !aktif,
    });
  }

  Future<void> deleteOutlet(String id) async {
    await _firestore.collection('outlets').doc(id).delete();
  }
}
