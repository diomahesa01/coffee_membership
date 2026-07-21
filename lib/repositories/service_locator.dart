import '../features/wallet/services/wallet_service.dart';
import '../features/coupons/services/coupon_service.dart';
import '../features/loyalty/services/loyalty_service.dart';
import '../features/stamp_card/services/stamp_card_service.dart';
import '../features/admin/services/admin_management_service.dart';
import '../features/ai_recommendations/services/recommendation_engine.dart';
import '../features/ai_recommendations/services/smart_reward_service.dart';
import '../features/ai_recommendations/services/predictive_notification_service.dart';
import '../features/ai_recommendations/services/feature_flag_service.dart';
import '../features/ai_recommendations/services/ai_insights_service.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/admin_service.dart';
import '../services/kasir_service.dart';
import '../services/notification_service.dart';

class ServiceLocator {
  static final Map<Type, dynamic> _services = {};

  static T get<T>() {
    if (!_services.containsKey(T)) {
      _registerDefault(T);
    }
    return _services[T] as T;
  }

  static void register<T>(T service) {
    _services[T] = service;
  }

  static void _registerDefault(Type type) {
    if (type == AuthService) register(AuthService());
    if (type == UserService) register(UserService());
    if (type == AdminService) register(AdminService());
    if (type == KasirService) register(KasirService());
    if (type == NotificationService) register(NotificationService());
    if (type == WalletService) register(WalletService());
    if (type == CouponService) register(CouponService());
    if (type == LoyaltyService) register(LoyaltyService());
    if (type == StampCardService) register(StampCardService());
    if (type == AdminManagementService) register(AdminManagementService());
    if (type == RecommendationEngine) register(RecommendationEngine());
    if (type == SmartRewardService) register(SmartRewardService());
    if (type == PredictiveNotificationService) register(PredictiveNotificationService());
    if (type == FeatureFlagService) register(FeatureFlagService());
    if (type == AIInsightsService) register(AIInsightsService());
  }

  static void clear() {
    _services.clear();
  }
}
