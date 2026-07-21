class FeatureFlag {
  final String key;
  final bool enabled;
  final int rolloutPercentage;
  final String description;
  final DateTime updatedAt;

  const FeatureFlag({
    required this.key,
    required this.enabled,
    this.rolloutPercentage = 100,
    this.description = '',
    required this.updatedAt,
  });

  factory FeatureFlag.fromFirestore(Map<String, dynamic> data, String id) {
    return FeatureFlag(
      key: id,
      enabled: data['enabled'] as bool? ?? false,
      rolloutPercentage: data['rolloutPercentage'] as int? ?? 100,
      description: data['description'] as String? ?? '',
      updatedAt: (data['updatedAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'enabled': enabled,
      'rolloutPercentage': rolloutPercentage,
      'description': description,
      'updatedAt': updatedAt,
    };
  }
}
