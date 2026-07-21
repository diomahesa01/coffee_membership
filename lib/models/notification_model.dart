import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String judul;
  final String isi;
  final String? gambar;
  final String tipe;
  final String targetType;
  final String? targetId;
  final String? targetTier;
  final String status;
  final DateTime? createdAt;
  final DateTime? sentAt;
  final String createdBy;
  final int jumlahPenerima;

  NotificationModel({
    required this.id,
    required this.judul,
    required this.isi,
    this.gambar,
    required this.tipe,
    this.targetType = 'all_users',
    this.targetId,
    this.targetTier,
    this.status = 'draft',
    this.createdAt,
    this.sentAt,
    this.createdBy = 'system',
    this.jumlahPenerima = 0,
  });

  bool get isDraft => status == 'draft';
  bool get isTerkirim => status == 'terkirim';
  bool get isTerjadwal => status == 'terjadwal';
  bool get isGagal => status == 'gagal';

  static const List<String> tipeList = [
    'Promo',
    'Challenge',
    'Reward',
    'Membership',
    'Announcement',
  ];

  static const List<String> targetList = [
    'Semua Member',
    'Member Aktif',
    'Member Berdasarkan Tier',
    'Member Tertentu',
  ];

  static const List<String> statusList = [
    'Draft',
    'Terjadwal',
    'Terkirim',
    'Gagal',
  ];

  factory NotificationModel.fromFirestore(Map<String, dynamic> data, String id) {
    return NotificationModel(
      id: id,
      judul: data['judul'] ?? '',
      isi: data['isi'] ?? '',
      gambar: data['gambar'] as String?,
      tipe: data['tipe'] ?? 'Announcement',
      targetType: data['targetType'] ?? 'all_users',
      targetId: data['targetId'] as String?,
      targetTier: data['targetTier'] as String?,
      status: data['status'] ?? 'draft',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      sentAt: (data['sentAt'] as Timestamp?)?.toDate(),
      createdBy: data['createdBy'] ?? 'system',
      jumlahPenerima: (data['jumlahPenerima'] ?? 0) as int,
    );
  }
}
