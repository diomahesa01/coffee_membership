import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shift_model.dart';
import '../models/transaction_model.dart';

class CashierShiftService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _shiftsCollection = 'cashier_shifts';
  static const String _txCollection = 'cashier_transactions';

  Future<CashierShift?> getActiveShift(String cashierUid) async {
    final snapshot = await _firestore
        .collection(_shiftsCollection)
        .where('cashierUid', isEqualTo: cashierUid)
        .where('status', isEqualTo: 'OPEN')
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final doc = snapshot.docs.first;
    return CashierShift.fromFirestore(doc.data(), doc.id);
  }

  Stream<CashierShift?> watchActiveShift(String cashierUid) {
    return _firestore
        .collection(_shiftsCollection)
        .where('cashierUid', isEqualTo: cashierUid)
        .where('status', isEqualTo: 'OPEN')
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return CashierShift.fromFirestore(snap.docs.first.data(), snap.docs.first.id);
    });
  }

  Future<CashierShift> openShift({
    required String cashierUid,
    required String cashierName,
    required int openingBalance,
  }) async {
    final existing = await getActiveShift(cashierUid);
    if (existing != null) {
      throw Exception('Anda sudah memiliki shift yang aktif. Tutup shift sebelumnya terlebih dahulu.');
    }

    if (openingBalance < 0) {
      throw Exception('Modal awal tidak boleh negatif.');
    }

    final now = DateTime.now();
    final docRef = _firestore.collection(_shiftsCollection).doc();

    final shiftData = {
      'cashierUid': cashierUid,
      'cashierName': cashierName,
      'date': DateTime(now.year, now.month, now.day),
      'startTime': now,
      'endTime': null,
      'openingBalance': openingBalance,
      'closingBalance': null,
      'status': 'OPEN',
      'totalTransactions': 0,
      'totalSales': 0,
      'totalCashSales': 0,
      'totalNonCashSales': 0,
      'totalDiscount': 0,
      'totalRefund': 0,
      'difference': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await docRef.set(shiftData);

    return CashierShift.fromFirestore({
      ...shiftData,
      'createdAt': now,
      'updatedAt': now,
    }, docRef.id);
  }

  Future<CashierShift> closeShift({
    required String shiftId,
    required int closingBalance,
  }) async {
    final docRef = _firestore.collection(_shiftsCollection).doc(shiftId);
    final doc = await docRef.get();

    if (!doc.exists) {
      throw Exception('Shift tidak ditemukan.');
    }

    final shift = CashierShift.fromFirestore(doc.data()!, doc.id);

    if (!shift.isOpen) {
      throw Exception('Shift sudah ditutup.');
    }

    final cashSales = await _getShiftPaymentTotal(shiftId, 'Cash');
    final nonCashSales = await _getShiftPaymentTotalNonCash(shiftId);
    final totalSales = cashSales + nonCashSales;
    final transactions = await _getShiftTransactions(shiftId);
    final completedCount = transactions.where((t) => t.status == 'completed').length;
    final totalRefund = transactions.fold<int>(0, (acc, t) => acc + (t.refundAmount ?? 0));
    final totalDiscount = transactions.fold<int>(0, (acc, t) => acc + (t.discount ?? 0));

    final expectedTotal = shift.openingBalance + cashSales;
    final difference = closingBalance - expectedTotal;

    final now = DateTime.now();

    final updateData = {
      'closingBalance': closingBalance,
      'status': 'CLOSED',
      'endTime': now,
      'totalTransactions': completedCount,
      'totalSales': totalSales,
      'totalCashSales': cashSales,
      'totalNonCashSales': nonCashSales,
      'totalDiscount': totalDiscount,
      'totalRefund': totalRefund,
      'difference': difference,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await docRef.update(updateData);

    return shift.copyWith(
      closingBalance: closingBalance,
      status: 'CLOSED',
      endTime: now,
      totalTransactions: completedCount,
      totalSales: totalSales,
      totalCashSales: cashSales,
      totalNonCashSales: nonCashSales,
      totalDiscount: totalDiscount,
      totalRefund: totalRefund,
      difference: difference,
      updatedAt: now,
    );
  }

  Future<int> _getShiftPaymentTotal(String shiftId, String paymentMethod) async {
    final snapshot = await _firestore
        .collection(_txCollection)
        .where('shiftId', isEqualTo: shiftId)
        .where('paymentMethod', isEqualTo: paymentMethod)
        .where('status', isEqualTo: 'completed')
        .get();

    return snapshot.docs.fold<int>(
      0,
      (acc, doc) => acc + ((doc.data()['grandTotal'] as num?)?.toInt() ?? 0),
    );
  }

  Future<int> _getShiftPaymentTotalNonCash(String shiftId) async {
    final snapshot = await _firestore
        .collection(_txCollection)
        .where('shiftId', isEqualTo: shiftId)
        .where('status', isEqualTo: 'completed')
        .get();

    return snapshot.docs.fold<int>(
      0,
      (acc, doc) {
        final method = doc.data()['paymentMethod'] as String? ?? '';
        if (method == 'Cash') return acc;
        return acc + ((doc.data()['grandTotal'] as num?)?.toInt() ?? 0);
      },
    );
  }

  Future<List<CashierTransaction>> _getShiftTransactions(String shiftId) async {
    final snapshot = await _firestore
        .collection(_txCollection)
        .where('shiftId', isEqualTo: shiftId)
        .get();

    return snapshot.docs
        .map((doc) => CashierTransaction.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<List<CashierTransaction>> getShiftTransactions(String shiftId) async {
    return _getShiftTransactions(shiftId);
  }

  Stream<CashierShift?> getShiftById(String shiftId) {
    return _firestore
        .collection(_shiftsCollection)
        .doc(shiftId)
        .snapshots()
        .map((doc) =>
            doc.exists ? CashierShift.fromFirestore(doc.data()!, doc.id) : null);
  }

  Stream<List<CashierShift>> getShiftHistory(String cashierUid) {
    return _firestore
        .collection(_shiftsCollection)
        .where('cashierUid', isEqualTo: cashierUid)
        .orderBy('startTime', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => CashierShift.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Stream<List<CashierShift>> getShiftsInPeriod(DateTime start, DateTime end) {
    return _firestore
        .collection(_shiftsCollection)
        .where('startTime', isGreaterThanOrEqualTo: start)
        .where('startTime', isLessThan: end)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => CashierShift.fromFirestore(doc.data(), doc.id))
            .toList());
  }
}
