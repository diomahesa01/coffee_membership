import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/wallet_model.dart';

class WalletService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<WalletModel> getWalletStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(WalletModel(balance: 0));

    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return WalletModel(balance: 0);
      return WalletModel.fromFirestore(doc.data()!);
    });
  }

  Stream<List<WalletTransaction>> getTransactionHistory() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('wallet_transactions')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => WalletTransaction.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Future<void> topUp(int amount) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw 'User tidak ditemukan';

    await _firestore.runTransaction((transaction) async {
      final docRef = _firestore.collection('users').doc(uid);
      final doc = await transaction.get(docRef);
      if (!doc.exists) throw 'User tidak ditemukan';

      final currentBalance = doc.data()?['walletBalance'] ?? 0;
      final newBalance = currentBalance + amount;

      transaction.update(docRef, {
        'walletBalance': newBalance,
        'walletUpdatedAt': FieldValue.serverTimestamp(),
      });

      final walletTxRef = _firestore.collection('wallet_transactions').doc();
      transaction.set(walletTxRef, {
        'userId': uid,
        'type': 'top_up',
        'amount': amount,
        'balanceBefore': currentBalance,
        'balanceAfter': newBalance,
        'description': 'Top Up saldo',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> processPayment(int amount, String description) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw 'User tidak ditemukan';

    await _firestore.runTransaction((transaction) async {
      final docRef = _firestore.collection('users').doc(uid);
      final doc = await transaction.get(docRef);
      if (!doc.exists) throw 'User tidak ditemukan';

      final currentBalance = doc.data()?['walletBalance'] ?? 0;
      if (currentBalance < amount) throw 'Saldo tidak mencukupi';

      final newBalance = currentBalance - amount;

      transaction.update(docRef, {
        'walletBalance': newBalance,
        'walletUpdatedAt': FieldValue.serverTimestamp(),
      });

      final walletTxRef = _firestore.collection('wallet_transactions').doc();
      transaction.set(walletTxRef, {
        'userId': uid,
        'type': 'payment',
        'amount': amount,
        'balanceBefore': currentBalance,
        'balanceAfter': newBalance,
        'description': description,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
