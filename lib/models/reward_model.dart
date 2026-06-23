class RewardModel {
  final String id;
  final String nama;
  final String deskripsi;
  final int poinDibutuhkan;
  final String kategori;
  final bool tersedia;

  RewardModel({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.poinDibutuhkan,
    required this.kategori,
    required this.tersedia,
  });

  factory RewardModel.fromFirestore(
      Map<String, dynamic> data, String id) {
    return RewardModel(
      id: id,
      nama: data['nama'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      poinDibutuhkan: data['poinDibutuhkan'] ?? 0,
      kategori: data['kategori'] ?? 'Minuman',
      tersedia: data['tersedia'] ?? true,
    );
  }
}