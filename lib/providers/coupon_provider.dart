import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/coupons/services/coupon_service.dart';
import '../features/coupons/models/coupon_model.dart';

final couponServiceProvider = Provider<CouponService>((ref) {
  return CouponService();
});

final couponsStreamProvider = StreamProvider<List<CouponModel>>((ref) {
  return ref.read(couponServiceProvider).getAvailableCoupons();
});
