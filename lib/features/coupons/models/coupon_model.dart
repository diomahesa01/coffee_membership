class CouponModel {
  final String id;
  final String code;
  final String title;
  final String description;
  final String type;
  final int discountValue;
  final String? productId;
  final int minPurchase;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final int maxUsage;
  final int currentUsage;
  final DateTime createdAt;

  CouponModel({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.type,
    required this.discountValue,
    this.productId,
    this.minPurchase = 0,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.maxUsage = 100,
    this.currentUsage = 0,
    required this.createdAt,
  });

  bool get isExpired => DateTime.now().isAfter(endDate);
  bool get isAvailable => isActive && !isExpired && currentUsage < maxUsage;

  factory CouponModel.fromFirestore(Map<String, dynamic> data, String id) {
    return CouponModel(
      id: id,
      code: data['code'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      type: data['type'] ?? 'fixed',
      discountValue: data['discountValue'] ?? 0,
      productId: data['productId'],
      minPurchase: data['minPurchase'] ?? 0,
      startDate: data['startDate']?.toDate() ?? DateTime.now(),
      endDate: data['endDate']?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
      maxUsage: data['maxUsage'] ?? 100,
      currentUsage: data['currentUsage'] ?? 0,
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'code': code,
      'title': title,
      'description': description,
      'type': type,
      'discountValue': discountValue,
      'productId': productId,
      'minPurchase': minPurchase,
      'startDate': startDate,
      'endDate': endDate,
      'isActive': isActive,
      'maxUsage': maxUsage,
      'currentUsage': currentUsage,
      'createdAt': createdAt,
    };
  }
}
