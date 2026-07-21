import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/challenges/services/challenge_service.dart';
import '../features/challenges/models/challenge_model.dart';

final challengeServiceProvider = Provider<ChallengeService>((ref) {
  return ChallengeService();
});

final allChallengesProvider = StreamProvider<List<ChallengeModel>>((ref) {
  return ref.read(challengeServiceProvider).getAllChallenges();
});

final challengeProgressProvider = StreamProvider<Map<String, ChallengeProgressModel>>((ref) {
  return ref.read(challengeServiceProvider).getMyProgress();
});
