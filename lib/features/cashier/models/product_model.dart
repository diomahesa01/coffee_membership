class CashierProduct {
  final String id;
  final String nama;
  final int harga;
  final String kategori;
  final String keterangan;
  final String gambarUrl;
  final bool tersedia;

  const CashierProduct({
    required this.id,
    required this.nama,
    required this.harga,
    required this.kategori,
    this.keterangan = '',
    this.gambarUrl = '',
    this.tersedia = true,
  });

  factory CashierProduct.fromFirestore(Map<String, dynamic> data, String id) {
    return CashierProduct(
      id: id,
      nama: data['nama'] ?? '',
      harga: (data['harga'] ?? 0) as int,
      kategori: data['kategori'] ?? '',
      keterangan: data['keterangan'] ?? '',
      gambarUrl: data['gambarUrl'] ?? '',
      tersedia: data['tersedia'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'nama': nama,
      'harga': harga,
      'kategori': kategori,
      'keterangan': keterangan,
      'gambarUrl': gambarUrl,
      'tersedia': tersedia,
    };
  }
}
