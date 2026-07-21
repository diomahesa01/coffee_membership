class BusinessInsight {
  final String id;
  final String type;
  final String title;
  final String description;
  final double severity;
  final String category;
  final String recommendation;
  final Map<String, dynamic>? metrics;

  const BusinessInsight({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.severity,
    required this.category,
    required this.recommendation,
    this.metrics,
  });
}

class ChurnPrediction {
  final String userId;
  final String customerName;
  final double churnProbability;
  final int daysSinceLastVisit;
  final String riskLevel;
  final String suggestedAction;

  const ChurnPrediction({
    required this.userId,
    required this.customerName,
    required this.churnProbability,
    required this.daysSinceLastVisit,
    required this.riskLevel,
    required this.suggestedAction,
  });
}

class RevenueForecast {
  final DateTime period;
  final double predictedRevenue;
  final double lowerBound;
  final double upperBound;
  final double confidenceLevel;

  const RevenueForecast({
    required this.period,
    required this.predictedRevenue,
    required this.lowerBound,
    required this.upperBound,
    required this.confidenceLevel,
  });
}

class CampaignSuggestion {
  final String name;
  final String description;
  final String targetSegment;
  final int estimatedReach;
  final String rewardType;
  final double predictedEffectiveness;
  final String rationale;
  final double estimatedCost;

  const CampaignSuggestion({
    required this.name,
    required this.description,
    required this.targetSegment,
    required this.estimatedReach,
    required this.rewardType,
    required this.predictedEffectiveness,
    required this.rationale,
    required this.estimatedCost,
  });
}
