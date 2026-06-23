import 'package:cloud_firestore/cloud_firestore.dart';

class TransaksiModel {
  final String id;
  final int nominal;
  final int poinDapat;
  final DateTime tanggal;
  final String keterangan;

  TransaksiModel({
    required this.id,
    required this.nominal,
    required this.poinDapat,
    required this.tanggal,
    required this.keterangan,
  });

  factory TransaksiModel.fromFirestore(
      Map<String, dynamic> data, String id) {
    return TransaksiModel(
      id: id,
      nominal: data['nominal'] ?? 0,
      poinDapat: data['poinDapat'] ?? 0,
      tanggal: (data['tanggal'] as Timestamp).toDate(),
      keterangan: data['keterangan'] ?? '',
    );
  }
}