import 'package:cloud_firestore/cloud_firestore.dart';

class ChallengeModel {
  final String id;
  final String judul;
  final String deskripsi;
  final int targetTransaksi;
  final int bonusPoin;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final bool aktif;

  ChallengeModel({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.targetTransaksi,
    required this.bonusPoin,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.aktif,
  });

  bool get sedangBerlangsung {
    final sekarang = DateTime.now();
    return aktif &&
        sekarang.isAfter(tanggalMulai) &&
        sekarang.isBefore(tanggalSelesai);
  }

  bool get sudahBerakhir => DateTime.now().isAfter(tanggalSelesai);

  int get sisaHari {
    final sisaJam = tanggalSelesai.difference(DateTime.now()).inHours;
    if (sisaJam <= 0) return 0;
    return (sisaJam / 24).ceil();
  }

  factory ChallengeModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ChallengeModel(
      id: id,
      judul: data['judul'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      targetTransaksi: data['targetTransaksi'] ?? 5,
      bonusPoin: data['bonusPoin'] ?? 0,
      tanggalMulai: data['tanggalMulai'] != null
          ? (data['tanggalMulai'] as Timestamp).toDate()
          : DateTime.now(),
      tanggalSelesai: data['tanggalSelesai'] != null
          ? (data['tanggalSelesai'] as Timestamp).toDate()
          : DateTime.now(),
      aktif: data['aktif'] ?? true,
    );
  }
}