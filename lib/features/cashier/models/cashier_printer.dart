enum CashierPrinterStatus { disconnected, connecting, connected }

class CashierPrinter {
  final String name;
  final String address;

  const CashierPrinter({required this.name, required this.address});

  Map<String, dynamic> toJson() => {'name': name, 'address': address};

  factory CashierPrinter.fromJson(Map<String, dynamic> json) => CashierPrinter(
        name: json['name'] ?? '',
        address: json['address'] ?? '',
      );
}

class CashierPrinterState {
  final CashierPrinterStatus status;
  final CashierPrinter? printer;
  final String? message;
  final bool isScanning;
  final bool bluetoothOn;

  const CashierPrinterState({
    this.status = CashierPrinterStatus.disconnected,
    this.printer,
    this.message,
    this.isScanning = false,
    this.bluetoothOn = true,
  });

  bool get isConnected => status == CashierPrinterStatus.connected;

  CashierPrinterState copyWith({
    CashierPrinterStatus? status,
    CashierPrinter? printer,
    String? message,
    bool? isScanning,
    bool? bluetoothOn,
  }) {
    return CashierPrinterState(
      status: status ?? this.status,
      printer: printer ?? this.printer,
      message: message,
      isScanning: isScanning ?? this.isScanning,
      bluetoothOn: bluetoothOn ?? this.bluetoothOn,
    );
  }
}
