import 'package:cloud_firestore/cloud_firestore.dart';

class AchievementModel {
  final String id;
  final String nama;
  final String deskripsi;
  final String kategori;
  final String iconUrl;
  final int requiredValue;
  final String requiredType;
  final int rewardPoin;
  final int rewardXp;
  final bool aktif;
  final int urutan;

  AchievementModel({
    required this.id,
    required this.nama,
    required this.deskripsi,
    this.kategori = 'umum',
    this.iconUrl = '',
    this.requiredValue = 1,
    this.requiredType = 'transaksi',
    this.rewardPoin = 0,
    this.rewardXp = 0,
    this.aktif = true,
    this.urutan = 0,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'nama': nama,
      'deskripsi': deskripsi,
      'kategori': kategori,
      'iconUrl': iconUrl,
      'requiredValue': requiredValue,
      'requiredType': requiredType,
      'rewardPoin': rewardPoin,
      'rewardXp': rewardXp,
      'aktif': aktif,
      'urutan': urutan,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory AchievementModel.fromFirestore(Map<String, dynamic> data, String id) {
    return AchievementModel(
      id: id,
      nama: data['nama'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      kategori: data['kategori'] ?? 'umum',
      iconUrl: data['iconUrl'] ?? '',
      requiredValue: data['requiredValue'] ?? 1,
      requiredType: data['requiredType'] ?? 'transaksi',
      rewardPoin: data['rewardPoin'] ?? 0,
      rewardXp: data['rewardXp'] ?? 0,
      aktif: data['aktif'] ?? true,
      urutan: data['urutan'] ?? 0,
    );
  }
}

class UserAchievementModel {
  final String id;
  final String achievementId;
  final String userId;
  final bool unlocked;
  final DateTime? unlockedAt;
  final bool rewardClaimed;
  final double progress;

  UserAchievementModel({
    required this.id,
    required this.achievementId,
    required this.userId,
    this.unlocked = false,
    this.unlockedAt,
    this.rewardClaimed = false,
    this.progress = 0.0,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'achievementId': achievementId,
      'userId': userId,
      'unlocked': unlocked,
      'unlockedAt': unlockedAt != null ? Timestamp.fromDate(unlockedAt!) : null,
      'rewardClaimed': rewardClaimed,
      'progress': progress,
    };
  }

  factory UserAchievementModel.fromFirestore(Map<String, dynamic> data, String id) {
    return UserAchievementModel(
      id: id,
      achievementId: data['achievementId'] ?? '',
      userId: data['userId'] ?? '',
      unlocked: data['unlocked'] ?? false,
      unlockedAt: data['unlockedAt'] != null
          ? (data['unlockedAt'] as Timestamp).toDate()
          : null,
      rewardClaimed: data['rewardClaimed'] ?? false,
      progress: (data['progress'] ?? 0.0).toDouble(),
    );
  }
}
