import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/gamification/services/gamification_service.dart';
import '../features/gamification/models/gamification_model.dart';

final gamificationServiceProvider = Provider<GamificationService>((ref) {
  return GamificationService();
});

final xpHistoryProvider = StreamProvider<List<XpTransactionModel>>((ref) {
  return ref.read(gamificationServiceProvider).getXpHistory();
});

final streakProvider = StreamProvider<StreakModel?>((ref) {
  return ref.read(gamificationServiceProvider).getCurrentStreak();
});
