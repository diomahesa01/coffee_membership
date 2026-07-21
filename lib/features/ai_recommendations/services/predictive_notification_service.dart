import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/user_model.dart';
import '../../../services/notification_service.dart';
import '../../../config/app_config.dart';
import '../models/recommendation_models.dart';
import 'recommendation_engine.dart';

class PredictiveNotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();
  final RecommendationEngine _engine = RecommendationEngine();

  Future<List<PredictiveNotificationTrigger>> evaluateTriggers(UserModel user) async {
    final triggers = <PredictiveNotificationTrigger>[];
    final profile = await _engine.buildProfile(user);

    if (profile.isAtRisk && profile.daysSinceLastVisit > 21) {
      triggers.add(PredictiveNotificationTrigger(
        type: 'churn_prevention',
        title: 'Kami Merindukanmu! ☕',
        body: 'Sudah ${profile.daysSinceLastVisit} hari sejak kunjungan terakhirmu. Yuk mampir dan dapatkan reward spesial!',
        priority: 5,
        targetRoute: '/promo',
        data: {'type': 'churn_prevention', 'daysAway': profile.daysSinceLastVisit},
      ));
    }

    if (profile.totalPoints >= AppConfig.birthdayBonusPoints && user.poin >= 50) {
      triggers.add(PredictiveNotificationTrigger(
        type: 'redemption_reminder',
        title: 'Poinmu Menunggu! 🎯',
        body: 'Kamu punya ${user.poin} poin yang siap ditukarkan. Yuk lihat reward terbaru!',
        priority: 4,
        targetRoute: '/reward',
        data: {'type': 'redemption_reminder', 'points': user.poin},
      ));
    }

    if (user.level == 'Bronze' || user.level == 'Silver') {
      final transactions = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: user.uid)
          .get();
      int totalSpending = 0;
      for (final doc in transactions.docs) {
        totalSpending += (doc.data()['grandTotal'] ?? 0) as int;
      }

      String nextTier;
      int nextThreshold;
      if (user.level == 'Bronze') {
        nextTier = 'Silver';
        nextThreshold = AppConfig.silverThreshold;
      } else {
        nextTier = 'Gold';
        nextThreshold = AppConfig.goldThreshold;
      }

      final sisa = nextThreshold - totalSpending;
      if (sisa > 0 && sisa <= 200000) {
        triggers.add(PredictiveNotificationTrigger(
          type: 'membership_upgrade',
          title: 'Hampir Naik Level! 🏆',
          body: 'Tinggal $_formatRupiah(sisa) lagi untuk naik ke level $nextTier!',
          priority: 4,
          targetRoute: '/loyalty-levels',
          data: {'type': 'upgrade_opportunity', 'nextTier': nextTier, 'remaining': sisa},
        ));
      }
    }

    if (_isWeekend()) {
      triggers.add(PredictiveNotificationTrigger(
        type: 'weekend_promo',
        title: 'Weekend Special! 🎉',
        body: 'Nikmati promo spesial akhir pekan hanya untuk member!',
        priority: 2,
        targetRoute: '/promo',
        data: {'type': 'weekend_promo'},
      ));
    }

    triggers.sort((a, b) => b.priority.compareTo(a.priority));
    return triggers;
  }

  Future<void> sendPredictiveNotifications(UserModel user) async {
    final triggers = await evaluateTriggers(user);
    final sentToday = await _getSentToday(user.uid);

    for (final trigger in triggers) {
      if (sentToday.contains(trigger.type)) continue;

      await _notificationService.showLocalNotification(
        title: trigger.title,
        body: trigger.body,
      );

      await _recordSentNotification(user.uid, trigger);

      break;
    }
  }

  Future<Set<String>> _getSentToday(String uid) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final sent = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: uid)
        .where('type', isEqualTo: 'predictive')
        .where('createdAt', isGreaterThanOrEqualTo: startOfDay)
        .get();

    return sent.docs.map((d) => d.data()['triggerType'] as String? ?? '').toSet();
  }

  Future<void> _recordSentNotification(String uid, PredictiveNotificationTrigger trigger) async {
    await _firestore.collection('notifications').add({
      'userId': uid,
      'type': 'predictive',
      'triggerType': trigger.type,
      'title': trigger.title,
      'body': trigger.body,
      'createdAt': FieldValue.serverTimestamp(),
      'read': false,
    });
  }

  bool _isWeekend() {
    final weekday = DateTime.now().weekday;
    return weekday == DateTime.saturday || weekday == DateTime.sunday;
  }
}

String _formatRupiah(int angka) {
  final result = angka.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
  return 'Rp $result';
}
