import 'package:cloud_firestore/cloud_firestore.dart';

class RewardModel {
  final String id;
  final String nama;
  final String deskripsi;
  final int poinDibutuhkan;
  final String kategori;
  final bool tersedia;
  final String? gambar;
  final int stock;
  final DateTime? tanggalMulai;
  final DateTime? tanggalSelesai;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int jumlahDitukar;

  RewardModel({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.poinDibutuhkan,
    required this.kategori,
    required this.tersedia,
    this.gambar,
    this.stock = 0,
    this.tanggalMulai,
    this.tanggalSelesai,
    this.createdAt,
    this.updatedAt,
    this.jumlahDitukar = 0,
  });

  String get status {
    final now = DateTime.now();
    if (!tersedia && stock <= 0 && tanggalMulai == null) return 'Draft';
    if (!tersedia) return 'Nonaktif';
    if (stock <= 0) return 'Habis';
    if (tanggalMulai != null && now.isBefore(tanggalMulai!)) return 'Draft';
    if (tanggalSelesai != null && now.isAfter(tanggalSelesai!)) return 'Nonaktif';
    return 'Aktif';
  }

  bool get isAktif => status == 'Aktif';

  factory RewardModel.fromFirestore(Map<String, dynamic> data, String id) {
    return RewardModel(
      id: id,
      nama: data['nama'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      poinDibutuhkan: (data['poinDibutuhkan'] ?? 0) as int,
      kategori: data['kategori'] ?? 'Voucher',
      tersedia: data['tersedia'] ?? true,
      gambar: data['gambar'] as String?,
      stock: (data['stock'] ?? 0) as int,
      tanggalMulai: (data['tanggalMulai'] as Timestamp?)?.toDate(),
      tanggalSelesai: (data['tanggalSelesai'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      jumlahDitukar: (data['jumlahDitukar'] ?? 0) as int,
    );
  }

  static const List<String> kategoriList = [
    'Voucher',
    'Produk Gratis',
    'Diskon',
    'Merchandise',
    'Benefit Membership',
    'Custom',
  ];
}

class RedemptionModel {
  final String id;
  final String userId;
  final String rewardId;
  final String namaReward;
  final int poinDipakai;
  final String status;
  final DateTime? createdAt;

  RedemptionModel({
    required this.id,
    required this.userId,
    required this.rewardId,
    required this.namaReward,
    required this.poinDipakai,
    required this.status,
    this.createdAt,
  });

  factory RedemptionModel.fromFirestore(Map<String, dynamic> data, String id) {
    return RedemptionModel(
      id: id,
      userId: data['userId'] ?? '',
      rewardId: data['rewardId'] ?? '',
      namaReward: data['namaReward'] ?? '',
      poinDipakai: (data['poinDipakai'] ?? 0) as int,
      status: data['status'] ?? 'berhasil',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
