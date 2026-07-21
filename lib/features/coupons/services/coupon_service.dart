import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/coupon_model.dart';
import '../../../utils/logger.dart';

class CouponService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<CouponModel>> getAvailableCoupons() {
    final now = DateTime.now();
    return _firestore
        .collection('coupons')
        .where('isActive', isEqualTo: true)
        .where('endDate', isGreaterThan: now)
        .orderBy('endDate', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => CouponModel.fromFirestore(doc.data(), doc.id)).toList());
  }

  Stream<List<CouponModel>> getAllCoupons() {
    return _firestore
        .collection('coupons')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => CouponModel.fromFirestore(doc.data(), doc.id)).toList());
  }

  Future<void> createCoupon(CouponModel coupon) async {
    await _firestore.collection('coupons').add(coupon.toFirestore());
    Logger.info('Coupon created: ${coupon.code}');
  }

  Future<void> updateCoupon(String id, Map<String, dynamic> data) async {
    await _firestore.collection('coupons').doc(id).update(data);
  }

  Future<void> toggleCoupon(String id, bool isActive) async {
    await _firestore.collection('coupons').doc(id).update({'isActive': isActive});
  }

  Future<void> deleteCoupon(String id) async {
    await _firestore.collection('coupons').doc(id).delete();
  }

  Future<bool> validateCoupon(String code, int orderTotal) async {
    final snap = await _firestore
        .collection('coupons')
        .where('code', isEqualTo: code.toUpperCase())
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return false;

    final coupon = CouponModel.fromFirestore(snap.docs.first.data(), snap.docs.first.id);
    if (coupon.isExpired) return false;
    if (coupon.currentUsage >= coupon.maxUsage) return false;
    if (orderTotal < coupon.minPurchase) return false;

    return true;
  }

  Future<int> applyCoupon(String code, int orderTotal) async {
    final snap = await _firestore
        .collection('coupons')
        .where('code', isEqualTo: code.toUpperCase())
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) throw 'Kupon tidak valid';

    final coupon = CouponModel.fromFirestore(snap.docs.first.data(), snap.docs.first.id);

    if (coupon.isExpired) throw 'Kupon sudah kadaluarsa';
    if (coupon.currentUsage >= coupon.maxUsage) throw 'Kupon sudah habis';
    if (orderTotal < coupon.minPurchase) throw 'Minimal belanja Rp ${coupon.minPurchase}';

    int discount = 0;
    if (coupon.type == 'fixed') {
      discount = coupon.discountValue;
    } else if (coupon.type == 'percentage') {
      discount = (orderTotal * coupon.discountValue ~/ 100);
    }

    await _firestore.collection('coupons').doc(coupon.id).update({
      'currentUsage': FieldValue.increment(1),
    });

    return discount;
  }
}
