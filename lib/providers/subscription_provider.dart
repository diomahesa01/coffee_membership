import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/subscriptions/services/subscription_service.dart';
import '../features/subscriptions/models/subscription_model.dart';

final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  return SubscriptionService();
});

final subscriptionPlansProvider = StreamProvider<List<SubscriptionPlanModel>>((ref) {
  return ref.read(subscriptionServiceProvider).getAllPlans();
});

final userSubscriptionProvider = StreamProvider<UserSubscriptionModel?>((ref) {
  return ref.read(subscriptionServiceProvider).getMySubscription();
});
