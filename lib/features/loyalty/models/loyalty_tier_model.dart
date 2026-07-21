class LoyaltyTierModel {
  final String name;
  final int minSpending;
  final String description;
  final List<String> benefits;
  final String colorHex;

  const LoyaltyTierModel({
    required this.name,
    required this.minSpending,
    required this.description,
    required this.benefits,
    required this.colorHex,
  });

  static const List<LoyaltyTierModel> tiers = [
    LoyaltyTierModel(
      name: 'Bronze',
      minSpending: 0,
      description: 'Mulai perjalanan membership Anda',
      benefits: ['Poin reward dasar', 'Akses ke promo reguler', 'Birthday bonus 100 poin'],
      colorHex: '0xFF8D6E63',
    ),
    LoyaltyTierModel(
      name: 'Silver',
      minSpending: 500000,
      description: 'Nikmati manfaat lebih',
      benefits: [
        'Semua benefit Bronze',
        'Bonus poin 1.5x',
        'Kupon diskon spesial',
        'Akses early bird promo',
      ],
      colorHex: '0xFF607D8B',
    ),
    LoyaltyTierModel(
      name: 'Gold',
      minSpending: 2000000,
      description: 'Member premium dengan benefit eksklusif',
      benefits: [
        'Semua benefit Silver',
        'Bonus poin 2x',
        'Voucher gratis minuman',
        'Prioritas layanan',
        'Event eksklusif',
      ],
      colorHex: '0xFF6F4E37',
    ),
    LoyaltyTierModel(
      name: 'Platinum',
      minSpending: 5000000,
      description: 'Tier tertinggi untuk member paling loyal',
      benefits: [
        'Semua benefit Gold',
        'Bonus poin 3x',
        'Voucher gratis menu apapun',
        'Undangan event VIP',
        'Hadiah ulang tahun spesial',
        'Customer service prioritas',
      ],
      colorHex: '0xFF5C6BC0',
    ),
  ];

  static LoyaltyTierModel getTier(int totalSpending) {
    if (totalSpending >= 5000000) return tiers[3];
    if (totalSpending >= 2000000) return tiers[2];
    if (totalSpending >= 500000) return tiers[1];
    return tiers[0];
  }

  static int getNextTierThreshold(int totalSpending) {
    if (totalSpending < 500000) return 500000;
    if (totalSpending < 2000000) return 2000000;
    if (totalSpending < 5000000) return 5000000;
    return 5000000;
  }

  static String getNextTierName(int totalSpending) {
    if (totalSpending < 500000) return 'Silver';
    if (totalSpending < 2000000) return 'Gold';
    if (totalSpending < 5000000) return 'Platinum';
    return 'Platinum';
  }

  static double getProgress(int totalSpending) {
    if (totalSpending >= 5000000) return 1.0;
    if (totalSpending >= 2000000) return (totalSpending - 2000000) / (5000000 - 2000000);
    if (totalSpending >= 500000) return (totalSpending - 500000) / (2000000 - 500000);
    return totalSpending / 500000;
  }
}
