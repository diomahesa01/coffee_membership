class RecommendedItem {
  final String id;
  final String title;
  final String subtitle;
  final String type;
  final double score;
  final String? imageUrl;
  final Map<String, dynamic> metadata;

  const RecommendedItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.score,
    this.imageUrl,
    this.metadata = const {},
  });
}

class PersonalizedSection {
  final String title;
  final String subtitle;
  final List<RecommendedItem> items;
  final String sectionType;

  const PersonalizedSection({
    required this.title,
    required this.subtitle,
    required this.items,
    required this.sectionType,
  });
}

class CustomerPreferenceProfile {
  final String userId;
  final String preferredCategory;
  final double averageOrderValue;
  final int frequencyLast30Days;
  final String preferredTier;
  final List<String> favoriteCategories;
  final int totalPoints;
  final int totalRedemptions;
  final bool hasBirthdayThisMonth;
  final int daysSinceLastVisit;
  final bool isAtRisk;

  const CustomerPreferenceProfile({
    required this.userId,
    this.preferredCategory = '',
    this.averageOrderValue = 0,
    this.frequencyLast30Days = 0,
    this.preferredTier = 'Bronze',
    this.favoriteCategories = const [],
    this.totalPoints = 0,
    this.totalRedemptions = 0,
    this.hasBirthdayThisMonth = false,
    this.daysSinceLastVisit = 999,
    this.isAtRisk = false,
  });
}

class SmartRewardSuggestion {
  final String rewardId;
  final String rewardName;
  final int pointsRequired;
  final int userPoints;
  final double relevanceScore;
  final String reason;
  final bool isAffordable;

  const SmartRewardSuggestion({
    required this.rewardId,
    required this.rewardName,
    required this.pointsRequired,
    required this.userPoints,
    required this.relevanceScore,
    required this.reason,
    required this.isAffordable,
  });
}

class PredictiveNotificationTrigger {
  final String type;
  final String title;
  final String body;
  final int priority;
  final String? targetRoute;
  final Map<String, dynamic>? data;

  const PredictiveNotificationTrigger({
    required this.type,
    required this.title,
    required this.body,
    required this.priority,
    this.targetRoute,
    this.data,
  });
}
