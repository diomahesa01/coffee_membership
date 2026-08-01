class HoldCartItem {
  final String productId;
  final String nama;
  final int harga;
  final int quantity;
  final int subtotal;
  final String kategori;

  HoldCartItem({
    required this.productId,
    required this.nama,
    required this.harga,
    required this.quantity,
    required this.subtotal,
    required this.kategori,
  });

  factory HoldCartItem.fromMap(Map<String, dynamic> data) {
    return HoldCartItem(
      productId: data['productId'] ?? '',
      nama: data['nama'] ?? '',
      harga: (data['harga'] ?? 0) as int,
      quantity: (data['quantity'] ?? 0) as int,
      subtotal: (data['subtotal'] ?? 0) as int,
      kategori: data['kategori'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'nama': nama,
      'harga': harga,
      'quantity': quantity,
      'subtotal': subtotal,
      'kategori': kategori,
    };
  }
}

class HoldOrder {
  final String id;
  final String customerName;
  final String tableNumber;
  final String orderType;
  final List<HoldCartItem> items;
  final int subtotal;
  final String notes;
  final DateTime createdAt;
  final DateTime heldAt;

  HoldOrder({
    required this.id,
    required this.customerName,
    required this.tableNumber,
    required this.orderType,
    required this.items,
    required this.subtotal,
    this.notes = '',
    required this.createdAt,
    required this.heldAt,
  });

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  factory HoldOrder.fromFirestore(Map<String, dynamic> data, String id) {
    return HoldOrder(
      id: id,
      customerName: data['customerName'] ?? '',
      tableNumber: data['tableNumber'] ?? '',
      orderType: data['orderType'] ?? 'dine_in',
      items: (data['items'] as List? ?? [])
          .map((e) => HoldCartItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      subtotal: (data['subtotal'] ?? 0) as int,
      notes: data['notes'] ?? '',
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      heldAt: (data['heldAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'customerName': customerName,
      'tableNumber': tableNumber,
      'orderType': orderType,
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'notes': notes,
      'createdAt': createdAt,
      'heldAt': heldAt,
    };
  }
}
