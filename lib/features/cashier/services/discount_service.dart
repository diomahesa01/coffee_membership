import 'package:cloud_firestore/cloud_firestore.dart';

class CashierDiscountService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'cashier_discounts';

  Stream<QuerySnapshot> getDiscounts() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> addDiscount({
    required String name,
    required int percentage,
  }) async {
    await _firestore.collection(_collection).add({
      'name': name,
      'percentage': percentage,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateDiscount({
    required String id,
    required String name,
    required int percentage,
  }) async {
    await _firestore.collection(_collection).doc(id).update({
      'name': name,
      'percentage': percentage,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteDiscount(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}
