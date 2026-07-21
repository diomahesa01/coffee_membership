import 'package:cloud_firestore/cloud_firestore.dart';

class TransaksiModel {
  final String id;
  final int nominal;
  final int poinDapat;
  final DateTime tanggal;
  final String keterangan;
  final String tipe;
  final String status;
  final List<dynamic> items; 
  final String tipePesanan; // 1. Variabel baru ditambahkan

  int get poin => poinDapat; 

  TransaksiModel({
    required this.id,
    required this.nominal,
    required this.poinDapat,
    required this.tanggal,
    required this.keterangan,
    required this.tipe,
    required this.status,
    required this.items,
    required this.tipePesanan, // 2. Tambahkan ke constructor
  });

  factory TransaksiModel.fromFirestore(
      Map<String, dynamic> data, String id) {
    return TransaksiModel(
      id: id,
      nominal: data['nominal'] ?? 0,
      poinDapat: data['poinDapat'] ?? 0,
      tanggal: data['tanggal'] != null ? data['tanggal'].toDate() : DateTime.now(),
      keterangan: data['keterangan'] ?? '',
      tipe: data['tipe'] ?? 'Top Up',
      status: data['status'] ?? 'Berhasil',
      items: data['items'] ?? [],
      tipePesanan: data['tipePesanan'] ?? '', // 3. Ambil dari database (default string kosong jika tidak ada)
    );
  }
}