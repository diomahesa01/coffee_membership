class CashierTransaction {
  final String id;
  final String invoice;
  final List<TransactionItem> items;
  final int subtotal;
  final int grandTotal;
  final String paymentMethod;
  final String cashierUid;
  final String? cashierName;
  final String status;
  final DateTime createdAt;
  final String notes;
  final int? discount;

  CashierTransaction({
    required this.id,
    required this.invoice,
    required this.items,
    required this.subtotal,
    required this.grandTotal,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.cashierName,
    this.notes = '',
    this.discount,
    this.cashierUid = '',
  });

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  factory CashierTransaction.fromFirestore(
      Map<String, dynamic> data, String id) {
    return CashierTransaction(
      id: id,
      invoice: data['invoice'] ?? '',
      items: (data['items'] as List? ?? [])
          .map((e) => TransactionItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      subtotal: (data['subtotal'] ?? 0) as int,
      grandTotal: (data['grandTotal'] ?? 0) as int,
      paymentMethod: data['paymentMethod'] ?? 'Cash',
      cashierName: data['cashierName'],
      cashierUid: data['cashierUid'] ?? '',
      status: data['status'] ?? 'completed',
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      notes: data['notes'] ?? '',
      discount: data['discount'] as int?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'invoice': invoice,
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'grandTotal': grandTotal,
      'paymentMethod': paymentMethod,
      'cashierUid': cashierUid,
      'cashierName': cashierName,
      'status': status,
      'createdAt': createdAt,
      'notes': notes,
      'discount': discount,
    };
  }
}

class TransactionItem {
  final String productId;
  final String nama;
  final int harga;
  final int quantity;
  final int subtotal;
  final String? kategori;

  TransactionItem({
    required this.productId,
    required this.nama,
    required this.harga,
    required this.quantity,
    required this.subtotal,
    this.kategori,
  });

  factory TransactionItem.fromMap(Map<String, dynamic> data) {
    return TransactionItem(
      productId: data['productId'] ?? '',
      nama: data['nama'] ?? '',
      harga: (data['harga'] ?? 0) as int,
      quantity: (data['quantity'] ?? 0) as int,
      subtotal: (data['subtotal'] ?? 0) as int,
      kategori: data['kategori'],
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
