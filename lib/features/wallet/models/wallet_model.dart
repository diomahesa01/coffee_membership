class WalletModel {
  final int balance;
  final String currency;
  final DateTime? lastUpdated;

  WalletModel({
    required this.balance,
    this.currency = 'IDR',
    this.lastUpdated,
  });

  factory WalletModel.fromFirestore(Map<String, dynamic> data) {
    return WalletModel(
      balance: data['walletBalance'] ?? 0,
      currency: data['walletCurrency'] ?? 'IDR',
      lastUpdated: data['walletUpdatedAt']?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'walletBalance': balance,
      'walletCurrency': currency,
      'walletUpdatedAt': lastUpdated,
    };
  }
}

class WalletTransaction {
  final String id;
  final String userId;
  final String type;
  final int amount;
  final int balanceBefore;
  final int balanceAfter;
  final String? referenceId;
  final String description;
  final DateTime createdAt;

  WalletTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.balanceBefore,
    required this.balanceAfter,
    this.referenceId,
    required this.description,
    required this.createdAt,
  });

  factory WalletTransaction.fromFirestore(Map<String, dynamic> data, String id) {
    return WalletTransaction(
      id: id,
      userId: data['userId'] ?? '',
      type: data['type'] ?? '',
      amount: data['amount'] ?? 0,
      balanceBefore: data['balanceBefore'] ?? 0,
      balanceAfter: data['balanceAfter'] ?? 0,
      referenceId: data['referenceId'],
      description: data['description'] ?? '',
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
    );
  }
}
