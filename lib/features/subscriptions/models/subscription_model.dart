import 'package:cloud_firestore/cloud_firestore.dart';

class SubscriptionPlanModel {
  final String id;
  final String nama;
  final String deskripsi;
  final int hargaBulanan;
  final int poinBonus;
  final String levelAkses;
  final List<String> benefits;
  final bool aktif;

  SubscriptionPlanModel({
    required this.id,
    required this.nama,
    this.deskripsi = '',
    this.hargaBulanan = 0,
    this.poinBonus = 0,
    this.levelAkses = 'bronze',
    this.benefits = const [],
    this.aktif = true,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'nama': nama,
      'deskripsi': deskripsi,
      'hargaBulanan': hargaBulanan,
      'poinBonus': poinBonus,
      'levelAkses': levelAkses,
      'benefits': benefits,
      'aktif': aktif,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory SubscriptionPlanModel.fromFirestore(Map<String, dynamic> data, String id) {
    return SubscriptionPlanModel(
      id: id,
      nama: data['nama'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      hargaBulanan: data['hargaBulanan'] ?? 0,
      poinBonus: data['poinBonus'] ?? 0,
      levelAkses: data['levelAkses'] ?? 'bronze',
      benefits: List<String>.from(data['benefits'] ?? []),
      aktif: data['aktif'] ?? true,
    );
  }
}

class UserSubscriptionModel {
  final String id;
  final String userId;
  final String planId;
  final String planNama;
  final String status;
  final DateTime mulai;
  final DateTime? berakhir;
  final int siklusTagihan;
  final bool autoRenew;

  UserSubscriptionModel({
    required this.id,
    required this.userId,
    required this.planId,
    this.planNama = '',
    this.status = 'active',
    required this.mulai,
    this.berakhir,
    this.siklusTagihan = 30,
    this.autoRenew = true,
  });

  bool get isActive => status == 'active';
  bool get isExpired =>
      berakhir != null && DateTime.now().isAfter(berakhir!);
  int get sisaHari {
    if (berakhir == null) return 0;
    final diff = berakhir!.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'planId': planId,
      'planNama': planNama,
      'status': status,
      'mulai': Timestamp.fromDate(mulai),
      'berakhir': berakhir != null ? Timestamp.fromDate(berakhir!) : null,
      'siklusTagihan': siklusTagihan,
      'autoRenew': autoRenew,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory UserSubscriptionModel.fromFirestore(Map<String, dynamic> data, String id) {
    return UserSubscriptionModel(
      id: id,
      userId: data['userId'] ?? '',
      planId: data['planId'] ?? '',
      planNama: data['planNama'] ?? '',
      status: data['status'] ?? 'active',
      mulai: data['mulai'] != null
          ? (data['mulai'] as Timestamp).toDate()
          : DateTime.now(),
      berakhir: data['berakhir'] != null
          ? (data['berakhir'] as Timestamp).toDate()
          : null,
      siklusTagihan: data['siklusTagihan'] ?? 30,
      autoRenew: data['autoRenew'] ?? true,
    );
  }
}
