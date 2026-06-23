import 'package:cloud_firestore/cloud_firestore.dart';

class PromoModel {
  final String id;
  final String judul;
  final String deskripsi;
  final String kategori;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final bool aktif;

  PromoModel({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.kategori,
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

  bool get akanDatang {
    return aktif && DateTime.now().isBefore(tanggalMulai);
  }

  bool get sudahBerakhir {
    return DateTime.now().isAfter(tanggalSelesai);
  }

  factory PromoModel.fromFirestore(Map<String, dynamic> data, String id) {
    return PromoModel(
      id: id,
      judul: data['judul'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      kategori: data['kategori'] ?? 'Event',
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