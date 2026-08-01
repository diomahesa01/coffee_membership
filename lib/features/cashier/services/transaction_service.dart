import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';

class CashierTransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _collection = 'cashier_transactions';
  static const String _sequencesCollection = 'cashier_order_sequences';

  static String _dateKey(DateTime date) {
    return '${date.year}${date.month.toString().padLeft(2, '0')}'
        '${date.day.toString().padLeft(2, '0')}';
  }

  static String formatOrderId(DateTime date, int seq) {
    return 'INV-${_dateKey(date)}-${seq.toString().padLeft(4, '0')}';
  }

  Stream<String> watchNextOrderId() {
    final now = DateTime.now();
    final dateKey = _dateKey(now);
    return _firestore
        .collection(_sequencesCollection)
        .doc(dateKey)
        .snapshots()
        .map((doc) {
      final seq = (doc.data()?['seq'] as num?)?.toInt() ?? 0;
      return formatOrderId(now, seq + 1);
    });
  }

  Future<Map<String, dynamic>> createTransaction({
    required List<Map<String, dynamic>> items,
    required int subtotal,
    int discount = 0,
    required int grandTotal,
    required String paymentMethod,
    String notes = '',
    String? customerName,
    String? tableNumber,
    String? orderType,
    int? amountReceived,
    int? changeAmount,
    String? shiftId,
  }) async {
    final uid = _auth.currentUser?.uid ?? '';
    final cashierName = _auth.currentUser?.displayName ?? 'Kasir';

    final now = DateTime.now();
    final dateKey = _dateKey(now);

    final txRef = _firestore.collection(_collection).doc();
    final counterRef = _firestore.collection(_sequencesCollection).doc(dateKey);

    final orderId = await _firestore.runTransaction((transaction) async {
      final counterSnap = await transaction.get(counterRef);
      final currentSeq = (counterSnap.data()?['seq'] as num?)?.toInt() ?? 0;
      final nextSeq = currentSeq + 1;
      final newOrderId = formatOrderId(now, nextSeq);

      transaction.set(counterRef, {
        'seq': nextSeq,
        'date': dateKey,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.set(txRef, {
        'invoice': newOrderId,
        'orderId': newOrderId,
        'items': items,
        'subtotal': subtotal,
        'discount': discount,
        'grandTotal': grandTotal,
        'paymentMethod': paymentMethod,
        'status': 'completed',
        'cashierUid': uid,
        'cashierName': cashierName,
        'notes': notes,
        'customerName': customerName,
        'tableNumber': tableNumber,
        'orderType': orderType,
        'createdAt': FieldValue.serverTimestamp(),
        'amountReceived': ?amountReceived,
        'changeAmount': ?changeAmount,
        'shiftId': ?shiftId,
      });

      return newOrderId;
    });

    return {
      'invoice': orderId,
      'orderId': orderId,
      'txId': txRef.id,
      'grandTotal': grandTotal,
    };
  }

  Stream<CashierTransaction?> getTransactionById(String docId) {
    return _firestore
        .collection(_collection)
        .doc(docId)
        .snapshots()
        .map((doc) => doc.exists
            ? CashierTransaction.fromFirestore(doc.data()!, doc.id)
            : null);
  }

  Future<void> processRefund({
    required String txId,
    required String type,
    required String reason,
    List<Map<String, dynamic>>? refundItems,
  }) async {
    final uid = _auth.currentUser?.uid ?? '';
    final displayName = _auth.currentUser?.displayName ?? 'Kasir';

    await _firestore.runTransaction((transaction) async {
      final docRef = _firestore.collection(_collection).doc(txId);
      final doc = await transaction.get(docRef);
      if (!doc.exists) throw Exception('Transaksi tidak ditemukan');

      final data = Map<String, dynamic>.from(doc.data()!);
      final currentStatus = data['status'] ?? 'completed';
      if (currentStatus == 'refunded') {
        throw Exception('Transaksi sudah direfund penuh');
      }

      final rawItems = (data['items'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      final currentItems = rawItems.map((e) => Map<String, dynamic>.from(e)).toList();
      final currentRefundHistory =
          (data['refundHistory'] as List?)?.cast<Map<String, dynamic>>() ?? [];

      int refundAmount = 0;
      final recordItems = <Map<String, dynamic>>[];
      final updatedItems = <Map<String, dynamic>>[];

      if (type == 'full') {
        for (final item in currentItems) {
          final qty = (item['quantity'] ?? 0) as int;
          final currentRefunded = (item['refundedQuantity'] ?? 0) as int;
          final remainingQty = qty - currentRefunded;

          if (remainingQty > 0) {
            final harga = (item['harga'] ?? 0) as int;
            final refundSubtotal = harga * remainingQty;
            refundAmount += refundSubtotal;
            recordItems.add({
              'productId': item['productId'],
              'nama': item['nama'],
              'harga': harga,
              'quantity': remainingQty,
              'subtotal': refundSubtotal,
            });
            item['refundedQuantity'] = qty;
          }
          updatedItems.add(item);
        }
      } else {
        final refundMap = <String, int>{};
        if (refundItems != null) {
          for (final ri in refundItems) {
            final pid = ri['productId'] as String;
            final rq = (ri['quantity'] ?? 0) as int;
            if (rq > 0) refundMap[pid] = rq;
          }
        }

        for (final item in currentItems) {
          final pid = item['productId'] as String;
          final requestQty = refundMap[pid] ?? 0;

          if (requestQty > 0) {
            final currentRefunded = (item['refundedQuantity'] ?? 0) as int;
            final qty = (item['quantity'] ?? 0) as int;
            final availableQty = qty - currentRefunded;

            if (requestQty > availableQty) {
              throw Exception(
                  'Jumlah refund untuk ${item['nama']} melebihi sisa quantity ($availableQty)');
            }

            final harga = (item['harga'] ?? 0) as int;
            final refundSubtotal = harga * requestQty;
            refundAmount += refundSubtotal;
            recordItems.add({
              'productId': pid,
              'nama': item['nama'],
              'harga': harga,
              'quantity': requestQty,
              'subtotal': refundSubtotal,
            });
            item['refundedQuantity'] = currentRefunded + requestQty;
          }
          updatedItems.add(item);
        }
      }

      if (refundAmount <= 0) throw Exception('Tidak ada item yang bisa direfund');

      final previousTotalRefunded =
          currentRefundHistory.fold<int>(0, (sum, r) => sum + ((r['amount'] ?? 0) as int));
      final newTotalRefunded = previousTotalRefunded + refundAmount;
      final grandTotal = (data['grandTotal'] ?? 0) as int;

      final newStatus = newTotalRefunded >= grandTotal ? 'refunded' : 'partially_refunded';

      final refundRecord = {
        'refundId':
            'REF/${DateTime.now().millisecondsSinceEpoch}',
        'type': type,
        'amount': refundAmount,
        'items': recordItems,
        'createdAt': DateTime.now(),
        'processedBy': uid,
        'processedByName': displayName,
        'reason': reason,
      };

      final updatedRefundHistory = [
        ...currentRefundHistory,
        refundRecord,
      ];

      transaction.update(docRef, {
        'status': newStatus,
        'isRefunded': true,
        'refundAmount': newTotalRefunded,
        'refundedAt': FieldValue.serverTimestamp(),
        'refundedBy': uid,
        'refundedByDisplay': displayName,
        'refundReason': reason,
        'items': updatedItems,
        'refundHistory': updatedRefundHistory,
      });
    });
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

  Stream<List<CashierTransaction>> getTransactionsInPeriod(DateTime start, DateTime end) {
    final uid = _auth.currentUser?.uid ?? '';
    return _firestore
        .collection(_collection)
        .where('cashierUid', isEqualTo: uid)
        .where('createdAt', isGreaterThanOrEqualTo: start)
        .where('createdAt', isLessThan: end)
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
