enum OrderStatus { pending, processed, ready, completed, cancelled }

class CashierOrder {
  final String id;
  final List<OrderItem> items;
  final int subtotal;
  final int total;
  final OrderStatus status;
  final String paymentMethod;
  final String? cashierUid;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String notes;

  CashierOrder({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.total,
    this.status = OrderStatus.pending,
    this.paymentMethod = 'Cash',
    this.cashierUid,
    required this.createdAt,
    this.updatedAt,
    this.notes = '',
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  String get statusLabel {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.processed:
        return 'Diproses';
      case OrderStatus.ready:
        return 'Siap';
      case OrderStatus.completed:
        return 'Selesai';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  factory CashierOrder.fromFirestore(Map<String, dynamic> data, String id) {
    return CashierOrder(
      id: id,
      items: (data['items'] as List? ?? [])
          .map((e) => OrderItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      subtotal: (data['subtotal'] ?? 0) as int,
      total: (data['total'] ?? 0) as int,
      status: OrderStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => OrderStatus.pending,
      ),
      paymentMethod: data['paymentMethod'] ?? 'Cash',
      cashierUid: data['cashierUid'],
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as dynamic)?.toDate(),
      notes: data['notes'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'total': total,
      'status': status.name,
      'paymentMethod': paymentMethod,
      'cashierUid': cashierUid,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'notes': notes,
    };
  }
}

class OrderItem {
  final String productId;
  final String nama;
  final int harga;
  final int quantity;
  final int subtotal;

  OrderItem({
    required this.productId,
    required this.nama,
    required this.harga,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderItem.fromMap(Map<String, dynamic> data) {
    return OrderItem(
      productId: data['productId'] ?? '',
      nama: data['nama'] ?? '',
      harga: (data['harga'] ?? 0) as int,
      quantity: (data['quantity'] ?? 0) as int,
      subtotal: (data['subtotal'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'nama': nama,
      'harga': harga,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}
