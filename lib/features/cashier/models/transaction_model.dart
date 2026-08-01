class CashierTransaction {
  final String id;
  final String invoice;
  final String orderId;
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
  final bool isRefunded;
  final int? refundAmount;
  final DateTime? refundedAt;
  final String? refundedBy;
  final String? refundedByDisplay;
  final String? refundReason;
  final String? customerName;
  final String? tableNumber;
  final String? orderType;
  final List<RefundRecord> refundHistory;
  final int? amountReceived;
  final int? changeAmount;
  final String? shiftId;

  CashierTransaction({
    required this.id,
    required this.invoice,
    this.orderId = '',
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
    this.isRefunded = false,
    this.refundAmount,
    this.refundedAt,
    this.refundedBy,
    this.refundedByDisplay,
    this.refundReason,
    this.customerName,
    this.tableNumber,
    this.orderType,
    this.refundHistory = const [],
    this.amountReceived,
    this.changeAmount,
    this.shiftId,
  });

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  String get displayId => orderId.isNotEmpty ? orderId : invoice;

  int get totalRefunded {
    if (refundHistory.isNotEmpty) {
      return refundHistory.fold(0, (sum, r) => sum + r.amount);
    }
    return refundAmount ?? 0;
  }

  int get remainingAmount => (grandTotal - totalRefunded).clamp(0, grandTotal);

  bool get canRefund => status == 'completed' || status == 'partially_refunded';

  factory CashierTransaction.fromFirestore(
      Map<String, dynamic> data, String id) {
    return CashierTransaction(
      id: id,
      invoice: data['invoice'] ?? '',
      orderId: data['orderId'] ?? '',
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
      isRefunded: data['isRefunded'] ?? false,
      refundAmount: data['refundAmount'] as int?,
      refundedAt: (data['refundedAt'] as dynamic)?.toDate(),
      refundedBy: data['refundedBy'] as String?,
      refundedByDisplay: data['refundedByDisplay'] as String?,
      refundReason: data['refundReason'] as String?,
      customerName: data['customerName'] as String?,
      tableNumber: data['tableNumber'] as String?,
      orderType: data['orderType'] as String?,
      refundHistory: (data['refundHistory'] as List?)
              ?.map(
                  (e) => RefundRecord.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      amountReceived: data['amountReceived'] as int?,
      changeAmount: data['changeAmount'] as int?,
      shiftId: data['shiftId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'invoice': invoice,
      'orderId': orderId,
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
      'isRefunded': isRefunded,
      'customerName': customerName,
      'tableNumber': tableNumber,
      'orderType': orderType,
    };
  }
}

class RefundRecord {
  final String refundId;
  final String type;
  final int amount;
  final List<RefundRecordItem> items;
  final DateTime createdAt;
  final String processedBy;
  final String processedByName;
  final String reason;

  RefundRecord({
    required this.refundId,
    required this.type,
    required this.amount,
    required this.items,
    required this.createdAt,
    required this.processedBy,
    required this.processedByName,
    required this.reason,
  });

  factory RefundRecord.fromMap(Map<String, dynamic> data) {
    return RefundRecord(
      refundId: data['refundId'] ?? '',
      type: data['type'] ?? 'full',
      amount: (data['amount'] ?? 0) as int,
      items: (data['items'] as List? ?? [])
          .map((e) =>
              RefundRecordItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      processedBy: data['processedBy'] ?? '',
      processedByName: data['processedByName'] ?? 'Kasir',
      reason: data['reason'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'refundId': refundId,
      'type': type,
      'amount': amount,
      'items': items.map((e) => e.toMap()).toList(),
      'createdAt': createdAt,
      'processedBy': processedBy,
      'processedByName': processedByName,
      'reason': reason,
    };
  }
}

class RefundRecordItem {
  final String productId;
  final String nama;
  final int harga;
  final int quantity;
  final int subtotal;

  RefundRecordItem({
    required this.productId,
    required this.nama,
    required this.harga,
    required this.quantity,
    required this.subtotal,
  });

  factory RefundRecordItem.fromMap(Map<String, dynamic> data) {
    return RefundRecordItem(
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

class TransactionItem {
  final String productId;
  final String nama;
  final int harga;
  final int quantity;
  final int subtotal;
  final String? kategori;
  final int refundedQuantity;

  TransactionItem({
    required this.productId,
    required this.nama,
    required this.harga,
    required this.quantity,
    required this.subtotal,
    this.kategori,
    this.refundedQuantity = 0,
  });

  int get remainingQuantity => quantity - refundedQuantity;

  factory TransactionItem.fromMap(Map<String, dynamic> data) {
    return TransactionItem(
      productId: data['productId'] ?? '',
      nama: data['nama'] ?? '',
      harga: (data['harga'] ?? 0) as int,
      quantity: (data['quantity'] ?? 0) as int,
      subtotal: (data['subtotal'] ?? 0) as int,
      kategori: data['kategori'],
      refundedQuantity: (data['refundedQuantity'] ?? 0) as int,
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
      'refundedQuantity': refundedQuantity,
    };
  }
}
