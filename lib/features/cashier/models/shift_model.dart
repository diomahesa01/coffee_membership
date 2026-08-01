class CashierShift {
  final String id;
  final String cashierUid;
  final String cashierName;
  final DateTime date;
  final DateTime startTime;
  final DateTime? endTime;
  final int openingBalance;
  final int? closingBalance;
  final String status;
  final int totalTransactions;
  final int totalSales;
  final int totalCashSales;
  final int totalNonCashSales;
  final int totalDiscount;
  final int totalRefund;
  final int? difference;
  final DateTime createdAt;
  final DateTime? updatedAt;

  CashierShift({
    required this.id,
    required this.cashierUid,
    required this.cashierName,
    required this.date,
    required this.startTime,
    this.endTime,
    required this.openingBalance,
    this.closingBalance,
    this.status = 'OPEN',
    this.totalTransactions = 0,
    this.totalSales = 0,
    this.totalCashSales = 0,
    this.totalNonCashSales = 0,
    this.totalDiscount = 0,
    this.totalRefund = 0,
    this.difference,
    required this.createdAt,
    this.updatedAt,
  });

  int get expectedTotal => openingBalance + totalCashSales;

  Duration? get duration {
    if (endTime == null) return null;
    return endTime!.difference(startTime);
  }

  String get durationText {
    if (duration == null) return '-';
    final d = duration!;
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    if (hours > 0) return '${hours}j ${minutes}m';
    return '${minutes}m';
  }

  bool get isOpen => status == 'OPEN';
  bool get isClosed => status == 'CLOSED';

  factory CashierShift.fromFirestore(Map<String, dynamic> data, String id) {
    return CashierShift(
      id: id,
      cashierUid: data['cashierUid'] ?? '',
      cashierName: data['cashierName'] ?? '',
      date: (data['date'] as dynamic)?.toDate() ?? DateTime.now(),
      startTime: (data['startTime'] as dynamic)?.toDate() ?? DateTime.now(),
      endTime: (data['endTime'] as dynamic)?.toDate(),
      openingBalance: (data['openingBalance'] ?? 0) as int,
      closingBalance: data['closingBalance'] as int?,
      status: data['status'] ?? 'OPEN',
      totalTransactions: (data['totalTransactions'] ?? 0) as int,
      totalSales: (data['totalSales'] ?? 0) as int,
      totalCashSales: (data['totalCashSales'] ?? 0) as int,
      totalNonCashSales: (data['totalNonCashSales'] ?? 0) as int,
      totalDiscount: (data['totalDiscount'] ?? 0) as int,
      totalRefund: (data['totalRefund'] ?? 0) as int,
      difference: data['difference'] as int?,
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as dynamic)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'cashierUid': cashierUid,
      'cashierName': cashierName,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'openingBalance': openingBalance,
      'closingBalance': closingBalance,
      'status': status,
      'totalTransactions': totalTransactions,
      'totalSales': totalSales,
      'totalCashSales': totalCashSales,
      'totalNonCashSales': totalNonCashSales,
      'totalDiscount': totalDiscount,
      'totalRefund': totalRefund,
      'difference': difference,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  CashierShift copyWith({
    String? id,
    String? cashierUid,
    String? cashierName,
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    int? openingBalance,
    int? closingBalance,
    String? status,
    int? totalTransactions,
    int? totalSales,
    int? totalCashSales,
    int? totalNonCashSales,
    int? totalDiscount,
    int? totalRefund,
    int? difference,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CashierShift(
      id: id ?? this.id,
      cashierUid: cashierUid ?? this.cashierUid,
      cashierName: cashierName ?? this.cashierName,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      openingBalance: openingBalance ?? this.openingBalance,
      closingBalance: closingBalance ?? this.closingBalance,
      status: status ?? this.status,
      totalTransactions: totalTransactions ?? this.totalTransactions,
      totalSales: totalSales ?? this.totalSales,
      totalCashSales: totalCashSales ?? this.totalCashSales,
      totalNonCashSales: totalNonCashSales ?? this.totalNonCashSales,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      totalRefund: totalRefund ?? this.totalRefund,
      difference: difference ?? this.difference,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
