import 'package:cloud_firestore/cloud_firestore.dart';

class XpTransactionModel {
  final String id;
  final String userId;
  final int xp;
  final String sumber;
  final String deskripsi;
  final String referenceId;
  final DateTime createdAt;

  XpTransactionModel({
    required this.id,
    required this.userId,
    this.xp = 0,
    this.sumber = '',
    this.deskripsi = '',
    this.referenceId = '',
    required this.createdAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'xp': xp,
      'sumber': sumber,
      'deskripsi': deskripsi,
      'referenceId': referenceId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory XpTransactionModel.fromFirestore(Map<String, dynamic> data, String id) {
    return XpTransactionModel(
      id: id,
      userId: data['userId'] ?? '',
      xp: data['xp'] ?? 0,
      sumber: data['sumber'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      referenceId: data['referenceId'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

class StreakModel {
  final String id;
  final String userId;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastVisitDate;
  final List<DateTime> visitDates;

  StreakModel({
    required this.id,
    required this.userId,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastVisitDate,
    this.visitDates = const [],
  });

  bool get isStreakActive {
    if (lastVisitDate == null) return false;
    final diff = DateTime.now().difference(lastVisitDate!).inHours;
    return diff < 48;
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastVisitDate': lastVisitDate != null
          ? Timestamp.fromDate(lastVisitDate!)
          : null,
      'visitDates': visitDates.map((d) => Timestamp.fromDate(d)).toList(),
    };
  }

  factory StreakModel.fromFirestore(Map<String, dynamic> data, String id) {
    return StreakModel(
      id: id,
      userId: data['userId'] ?? '',
      currentStreak: data['currentStreak'] ?? 0,
      longestStreak: data['longestStreak'] ?? 0,
      lastVisitDate: data['lastVisitDate'] != null
          ? (data['lastVisitDate'] as Timestamp).toDate()
          : null,
      visitDates: (data['visitDates'] as List<dynamic>?)
              ?.map((d) => (d as Timestamp).toDate())
              .toList() ??
          [],
    );
  }
}

class UserLevelModel {
  final int level;
  final int xpSaatIni;
  final int xpUntukLevelBerikutnya;

  UserLevelModel({
    this.level = 1,
    this.xpSaatIni = 0,
    this.xpUntukLevelBerikutnya = 100,
  });

  double get progress => xpSaatIni / xpUntukLevelBerikutnya;

  static const List<int> xpThresholds = [
    0, 100, 250, 500, 800, 1200, 1700, 2300, 3000, 3800,
    4700, 5700, 6800, 8000, 9300, 10700, 12200, 13800, 15500, 17300,
  ];

  static int getLevelFromXp(int totalXp) {
    int level = 1;
    for (int i = 1; i < xpThresholds.length; i++) {
      if (totalXp >= xpThresholds[i]) {
        level = i + 1;
      }
    }
    return level;
  }

  static int getXpForNextLevel(int level) {
    if (level >= xpThresholds.length) return 5000;
    return xpThresholds[level];
  }

  static int getXpForCurrentLevel(int level) {
    if (level <= 1) return 0;
    if (level > xpThresholds.length) return xpThresholds.last;
    return xpThresholds[level - 1];
  }
}
