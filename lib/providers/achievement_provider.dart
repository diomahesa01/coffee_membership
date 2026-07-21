import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/achievements/services/achievement_service.dart';
import '../features/achievements/models/achievement_model.dart';

final achievementServiceProvider = Provider<AchievementService>((ref) {
  return AchievementService();
});

final allAchievementsProvider = StreamProvider<List<AchievementModel>>((ref) {
  return ref.read(achievementServiceProvider).getAllAchievements();
});

final userAchievementsProvider = StreamProvider<List<UserAchievementModel>>((ref) {
  return ref.read(achievementServiceProvider).getMyAchievements();
});
