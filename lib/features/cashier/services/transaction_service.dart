import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';

class CashierTransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _collection = 'cashier_transactions';

  Future<Map<String, dynamic>> createTransaction({
    required List<Map<String, dynamic>> items,
    required int subtotal,
    int discount = 0,
    required int grandTotal,
    required String paymentMethod,
    String notes = '',
  }) async {
    final uid = _auth.currentUser?.uid ?? '';
    final cashierName = _auth.currentUser?.displayName ?? 'Kasir';

    final now = DateTime.now();
    final invoice =
        'INV/${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}/'
        'PS/'
        '${now.millisecondsSinceEpoch.toString().substring(6)}';

    final txRef = _firestore.collection(_collection).doc();

    await txRef.set({
      'invoice': invoice,
      'items': items,
      'subtotal': subtotal,
      'discount': discount,
      'grandTotal': grandTotal,
      'paymentMethod': paymentMethod,
      'status': 'completed',
      'cashierUid': uid,
      'cashierName': cashierName,
      'notes': notes,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return {'invoice': invoice, 'txId': txRef.id, 'grandTotal': grandTotal};
  }

  Stream<List<CashierTransaction>> getTransactions() {
    final uid = _auth.currentUser?.uid ?? '';
    return _firestore
        .collection(_collection)
        .where('cashierUid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) =>
                CashierTransaction.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Stream<Map<String, dynamic>> getTodaySummary() {
    final uid = _auth.currentUser?.uid ?? '';
    final start = DateTime.now();
    final dayStart = DateTime(start.year, start.month, start.day);
    return _firestore
        .collection(_collection)
        .where('cashierUid', isEqualTo: uid)
        .where('createdAt', isGreaterThanOrEqualTo: dayStart)
        .snapshots()
        .map((snap) {
      int grandTotal = 0;
      int count = 0;
      for (final doc in snap.docs) {
        final data = doc.data();
        if (data['status'] == 'completed') {
          grandTotal += (data['grandTotal'] as num?)?.toInt() ?? 0;
          count++;
        }
      }
      return {'count': count, 'total': grandTotal};
    });
  }
}
