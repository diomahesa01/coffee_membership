class CashierDiscount {
  final String id;
  final String name;
  final int percentage;
  final DateTime createdAt;

  CashierDiscount({
    required this.id,
    required this.name,
    required this.percentage,
    required this.createdAt,
  });

  factory CashierDiscount.fromFirestore(Map<String, dynamic> data, String id) {
    return CashierDiscount(
      id: id,
      name: data['name'] ?? '',
      percentage: (data['percentage'] ?? 0) as int,
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'percentage': percentage,
      'createdAt': createdAt,
    };
  }
}
