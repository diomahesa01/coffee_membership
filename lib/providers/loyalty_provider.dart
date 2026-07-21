import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/loyalty/services/loyalty_service.dart';
import '../features/loyalty/models/loyalty_tier_model.dart';

final loyaltyServiceProvider = Provider<LoyaltyService>((ref) {
  return LoyaltyService();
});
