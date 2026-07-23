class CashierCategory {
  final String id;
  final String name;
  final String color;
  final DateTime createdAt;

  CashierCategory({
    required this.id,
    required this.name,
    required this.color,
    required this.createdAt,
  });

  factory CashierCategory.fromFirestore(Map<String, dynamic> data, String id) {
    return CashierCategory(
      id: id,
      name: data['name'] ?? '',
      color: data['color'] ?? '#3E2723',
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'color': color,
      'createdAt': createdAt,
    };
  }
}
