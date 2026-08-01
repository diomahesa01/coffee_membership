import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cashier_table_model.dart';

class CashierTableService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'cashier_tables';

  Stream<List<CashierTable>> getTables() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) =>
                CashierTable.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Future<void> addTable({
    required String name,
    required String tableNumber,
  }) async {
    await _firestore.collection(_collection).add({
      'name': name,
      'tableNumber': tableNumber,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteTable(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}