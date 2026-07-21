import 'package:cloud_firestore/cloud_firestore.dart';

class ChallengeModel {
  final String id;
  final String judul;
  final String deskripsi;
  final String tipeChallenge;
  final int targetTransaksi;
  final int targetNominal;
  final int bonusPoin;
  final int bonusXp;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final bool aktif;
  final String badgeIcon;
  final int maxPeserta;
  final String createdBy;

  ChallengeModel({
    required this.id,
    required this.judul,
    required this.deskripsi,
    this.tipeChallenge = 'purchase_count',
    this.targetTransaksi = 5,
    this.targetNominal = 0,
    this.bonusPoin = 0,
    this.bonusXp = 0,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    this.aktif = true,
    this.badgeIcon = 'flag',
    this.maxPeserta = 0,
    this.createdBy = '',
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

  Map<String, dynamic> toFirestore() {
    return {
      'judul': judul,
      'deskripsi': deskripsi,
      'tipeChallenge': tipeChallenge,
      'targetTransaksi': targetTransaksi,
      'targetNominal': targetNominal,
      'bonusPoin': bonusPoin,
      'bonusXp': bonusXp,
      'tanggalMulai': Timestamp.fromDate(tanggalMulai),
      'tanggalSelesai': Timestamp.fromDate(tanggalSelesai),
      'aktif': aktif,
      'badgeIcon': badgeIcon,
      'maxPeserta': maxPeserta,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory ChallengeModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ChallengeModel(
      id: id,
      judul: data['judul'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      tipeChallenge: data['tipeChallenge'] ?? 'purchase_count',
      targetTransaksi: data['targetTransaksi'] ?? 5,
      targetNominal: data['targetNominal'] ?? 0,
      bonusPoin: data['bonusPoin'] ?? 0,
      bonusXp: data['bonusXp'] ?? 0,
      tanggalMulai: data['tanggalMulai'] != null
          ? (data['tanggalMulai'] as Timestamp).toDate()
          : DateTime.now(),
      tanggalSelesai: data['tanggalSelesai'] != null
          ? (data['tanggalSelesai'] as Timestamp).toDate()
          : DateTime.now(),
      aktif: data['aktif'] ?? true,
      badgeIcon: data['badgeIcon'] ?? 'flag',
      maxPeserta: data['maxPeserta'] ?? 0,
      createdBy: data['createdBy'] ?? '',
    );
  }
}

class ChallengeProgressModel {
  final String id;
  final String challengeId;
  final String userId;
  final int progressValue;
  final bool completed;
  final bool rewardGranted;
  final DateTime? completedAt;
  final DateTime updatedAt;

  ChallengeProgressModel({
    required this.id,
    required this.challengeId,
    required this.userId,
    this.progressValue = 0,
    this.completed = false,
    this.rewardGranted = false,
    this.completedAt,
    required this.updatedAt,
  });

  double persentase(int target) {
    if (target <= 0) return 0.0;
    return (progressValue / target).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toFirestore() {
    return {
      'challengeId': challengeId,
      'userId': userId,
      'progressValue': progressValue,
      'completed': completed,
      'rewardGranted': rewardGranted,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ChallengeProgressModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ChallengeProgressModel(
      id: id,
      challengeId: data['challengeId'] ?? '',
      userId: data['userId'] ?? '',
      progressValue: data['progressValue'] ?? 0,
      completed: data['completed'] ?? false,
      rewardGranted: data['rewardGranted'] ?? false,
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
