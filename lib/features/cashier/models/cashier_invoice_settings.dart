import 'transaction_model.dart';

class CashierInvoiceSettings {
  final String shopName;
  final String shopAddress;
  final String wifiPassword;
  final String instagram;
  final String footer;

  final bool showLogo;
  final bool showTableNumber;
  final bool showCustomerName;
  final bool showCashierName;
  final bool showPaymentMethod;
  final bool showQrCode;

  const CashierInvoiceSettings({
    required this.shopName,
    required this.shopAddress,
    required this.wifiPassword,
    required this.instagram,
    required this.footer,
    required this.showLogo,
    required this.showTableNumber,
    required this.showCustomerName,
    required this.showCashierName,
    required this.showPaymentMethod,
    required this.showQrCode,
  });

  factory CashierInvoiceSettings.defaults() => const CashierInvoiceSettings(
        shopName: 'Coffee Shop',
        shopAddress: 'Jl. Ahmad Yani No. 20\nPayakumbuh',
        wifiPassword: 'kopisantai123',
        instagram: '@coffeeshop',
        footer: 'Terima kasih telah berkunjung ☕️',
        showLogo: true,
        showTableNumber: true,
        showCustomerName: true,
        showCashierName: true,
        showPaymentMethod: true,
        showQrCode: true,
      );

  CashierInvoiceSettings copyWith({
    String? shopName,
    String? shopAddress,
    String? wifiPassword,
    String? instagram,
    String? footer,
    bool? showLogo,
    bool? showTableNumber,
    bool? showCustomerName,
    bool? showCashierName,
    bool? showPaymentMethod,
    bool? showQrCode,
  }) {
    return CashierInvoiceSettings(
      shopName: shopName ?? this.shopName,
      shopAddress: shopAddress ?? this.shopAddress,
      wifiPassword: wifiPassword ?? this.wifiPassword,
      instagram: instagram ?? this.instagram,
      footer: footer ?? this.footer,
      showLogo: showLogo ?? this.showLogo,
      showTableNumber: showTableNumber ?? this.showTableNumber,
      showCustomerName: showCustomerName ?? this.showCustomerName,
      showCashierName: showCashierName ?? this.showCashierName,
      showPaymentMethod: showPaymentMethod ?? this.showPaymentMethod,
      showQrCode: showQrCode ?? this.showQrCode,
    );
  }

  static const _emojiPattern = r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}'
      r'\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}\u{2764}]';

  /// Teks footer yang aman dicetak (font printer tidak mendukung emoji).
  String get printableFooter =>
      footer.replaceAll(RegExp(_emojiPattern, unicode: true), '').trim();

  /// Isi QR Code. Fleksibel untuk kebutuhan masa depan
  /// (cek status, loyalty, feedback, digital receipt).
  String qrPayload(CashierTransaction tx) => tx.displayId;

  Map<String, dynamic> toJson() => {
        'shopName': shopName,
        'shopAddress': shopAddress,
        'wifiPassword': wifiPassword,
        'instagram': instagram,
        'footer': footer,
        'showLogo': showLogo,
        'showTableNumber': showTableNumber,
        'showCustomerName': showCustomerName,
        'showCashierName': showCashierName,
        'showPaymentMethod': showPaymentMethod,
        'showQrCode': showQrCode,
      };

  factory CashierInvoiceSettings.fromJson(Map<String, dynamic> json) {
    final defaults = CashierInvoiceSettings.defaults();
    return CashierInvoiceSettings(
      shopName: json['shopName'] as String? ?? defaults.shopName,
      shopAddress: json['shopAddress'] as String? ?? defaults.shopAddress,
      wifiPassword: json['wifiPassword'] as String? ?? defaults.wifiPassword,
      instagram: json['instagram'] as String? ?? defaults.instagram,
      footer: json['footer'] as String? ?? defaults.footer,
      showLogo: json['showLogo'] as bool? ?? defaults.showLogo,
      showTableNumber:
          json['showTableNumber'] as bool? ?? defaults.showTableNumber,
      showCustomerName:
          json['showCustomerName'] as bool? ?? defaults.showCustomerName,
      showCashierName:
          json['showCashierName'] as bool? ?? defaults.showCashierName,
      showPaymentMethod:
          json['showPaymentMethod'] as bool? ?? defaults.showPaymentMethod,
      showQrCode: json['showQrCode'] as bool? ?? defaults.showQrCode,
    );
  }
}
