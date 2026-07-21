import 'package:cloud_firestore/cloud_firestore.dart';

class OutletModel {
  final String id;
  final String nama;
  final String alamat;
  final String kota;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final bool aktif;

  OutletModel({
    required this.id,
    required this.nama,
    this.alamat = '',
    this.kota = '',
    this.imageUrl = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.aktif = true,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'nama': nama,
      'alamat': alamat,
      'kota': kota,
      'imageUrl': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'aktif': aktif,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory OutletModel.fromFirestore(Map<String, dynamic> data, String id) {
    return OutletModel(
      id: id,
      nama: data['nama'] ?? '',
      alamat: data['alamat'] ?? '',
      kota: data['kota'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      aktif: data['aktif'] ?? true,
    );
  }
}

class PassportVisitModel {
  final String id;
  final String userId;
  final String outletId;
  final String outletNama;
  final DateTime visitedAt;
  final bool stamped;
  final String notes;

  PassportVisitModel({
    required this.id,
    required this.userId,
    required this.outletId,
    this.outletNama = '',
    required this.visitedAt,
    this.stamped = true,
    this.notes = '',
  });

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'outletId': outletId,
      'outletNama': outletNama,
      'visitedAt': Timestamp.fromDate(visitedAt),
      'stamped': stamped,
      'notes': notes,
    };
  }

  factory PassportVisitModel.fromFirestore(Map<String, dynamic> data, String id) {
    return PassportVisitModel(
      id: id,
      userId: data['userId'] ?? '',
      outletId: data['outletId'] ?? '',
      outletNama: data['outletNama'] ?? '',
      visitedAt: data['visitedAt'] != null
          ? (data['visitedAt'] as Timestamp).toDate()
          : DateTime.now(),
      stamped: data['stamped'] ?? true,
      notes: data['notes'] ?? '',
    );
  }
}
