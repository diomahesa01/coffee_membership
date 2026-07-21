import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/ai_recommendations/services/recommendation_engine.dart';
import '../features/ai_recommendations/services/smart_reward_service.dart';
import '../features/ai_recommendations/services/ai_insights_service.dart';
import '../features/ai_recommendations/services/predictive_notification_service.dart';
import '../features/ai_recommendations/services/feature_flag_service.dart';
import '../features/ai_recommendations/models/recommendation_models.dart';
import '../features/ai_recommendations/models/ai_insights_models.dart';

final recommendationEngineProvider = Provider<RecommendationEngine>((ref) {
  return RecommendationEngine();
});

final smartRewardServiceProvider = Provider<SmartRewardService>((ref) {
  return SmartRewardService();
});

final aiInsightsServiceProvider = Provider<AIInsightsService>((ref) {
  return AIInsightsService();
});

final predictiveNotificationServiceProvider = Provider<PredictiveNotificationService>((ref) {
  return PredictiveNotificationService();
});

final featureFlagServiceProvider = Provider<FeatureFlagService>((ref) {
  return FeatureFlagService();
});

final aiInsightsListProvider = FutureProvider<List<BusinessInsight>>((ref) async {
  final service = ref.read(aiInsightsServiceProvider);
  return service.getBusinessInsights();
});

final churnPredictionsProvider = FutureProvider<List<ChurnPrediction>>((ref) async {
  final service = ref.read(aiInsightsServiceProvider);
  return service.getChurnPredictions();
});

final revenueForecastProvider = FutureProvider<RevenueForecast?>((ref) async {
  final service = ref.read(aiInsightsServiceProvider);
  return service.getRevenueForecast();
});

final campaignSuggestionsProvider = FutureProvider<List<CampaignSuggestion>>((ref) async {
  final service = ref.read(aiInsightsServiceProvider);
  return service.getSmartCampaignSuggestions();
});
