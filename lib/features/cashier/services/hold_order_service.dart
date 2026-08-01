import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/hold_order_model.dart';

class HoldOrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _collection = 'hold_orders';

  Future<void> saveHoldOrder(HoldOrder order) async {
    await _firestore.collection(_collection).doc(order.id).set({
      ...order.toFirestore(),
      'cashierUid': _auth.currentUser?.uid ?? '',
    });
  }

  Stream<List<HoldOrder>> getHoldOrders() {
    final uid = _auth.currentUser?.uid ?? '';
    return _firestore
        .collection(_collection)
        .where('cashierUid', isEqualTo: uid)
        .orderBy('heldAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => HoldOrder.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Future<void> deleteHoldOrder(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}
