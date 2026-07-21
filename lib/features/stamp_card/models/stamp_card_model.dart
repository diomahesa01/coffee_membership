class StampCardModel {
  final String id;
  final String userId;
  final int totalStamps;
  final int maxStamps;
  final int currentStamps;
  final int freeRewardClaimed;
  final DateTime? lastStampAt;
  final DateTime createdAt;

  StampCardModel({
    required this.id,
    required this.userId,
    this.totalStamps = 0,
    this.maxStamps = 8,
    this.currentStamps = 0,
    this.freeRewardClaimed = 0,
    this.lastStampAt,
    required this.createdAt,
  });

  bool get isFull => currentStamps >= maxStamps;
  double get progress => currentStamps / maxStamps;

  factory StampCardModel.fromFirestore(Map<String, dynamic> data, String id) {
    return StampCardModel(
      id: id,
      userId: data['userId'] ?? '',
      totalStamps: data['totalStamps'] ?? 0,
      maxStamps: data['maxStamps'] ?? 8,
      currentStamps: data['currentStamps'] ?? 0,
      freeRewardClaimed: data['freeRewardClaimed'] ?? 0,
      lastStampAt: data['lastStampAt']?.toDate(),
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'totalStamps': totalStamps,
      'maxStamps': maxStamps,
      'currentStamps': currentStamps,
      'freeRewardClaimed': freeRewardClaimed,
      'lastStampAt': lastStampAt,
      'createdAt': createdAt,
    };
  }
}
