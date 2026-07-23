enum PaymentMethod {
  cash,
  qris,
  debit,
  credit,
  eWallet;

  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.qris:
        return 'QRIS';
      case PaymentMethod.debit:
        return 'Debit';
      case PaymentMethod.credit:
        return 'Credit';
      case PaymentMethod.eWallet:
        return 'E-Wallet';
    }
  }
}
