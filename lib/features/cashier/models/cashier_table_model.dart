class CashierTable {
  final String id;
  final String name;
  final String tableNumber;
  final String status;
  final DateTime createdAt;

  CashierTable({
    required this.id,
    required this.name,
    required this.tableNumber,
    this.status = 'occupied',
    required this.createdAt,
  });

  factory CashierTable.fromFirestore(Map<String, dynamic> data, String id) {
    return CashierTable(
      id: id,
      name: data['name'] ?? '',
      tableNumber: data['tableNumber'] ?? '',
      status: data['status'] ?? 'occupied',
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'tableNumber': tableNumber,
      'status': status,
      'createdAt': createdAt,
    };
  }
}