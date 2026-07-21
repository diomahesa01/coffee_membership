class MenuModel {
  final String id;
  final String nama;
  final int harga;
  final String keterangan;
  final String gambarUrl;
  final String kategori;

  const MenuModel({
    required this.id,
    required this.nama,
    required this.harga,
    this.keterangan = '',
    this.gambarUrl = '',
    required this.kategori,
  });

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'harga': harga,
      'keterangan': keterangan,
      'gambarUrl': gambarUrl,
      'kategori': kategori,
    };
  }

  factory MenuModel.fromMap(Map<String, dynamic> map, String id) {
    return MenuModel(
      id: id,
      nama: map['nama'] ?? '',
      harga: (map['harga'] ?? 0) as int,
      keterangan: map['keterangan'] ?? '',
      gambarUrl: map['gambarUrl'] ?? '',
      kategori: map['kategori'] ?? '',
    );
  }

  static const List<String> kategoriList = [
    'Kopi',
    'Non-Kopi',
    'Makanan',
    'Pastry',
  ];
}
