import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/user_model.dart';
import '../models/recommendation_models.dart';
import 'recommendation_engine.dart';

class SmartRewardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final RecommendationEngine _engine = RecommendationEngine();

  Future<List<SmartRewardSuggestion>> getSuggestions(UserModel user) async {
    final profile = await _engine.buildProfile(user);
    final rewards = await _firestore.collection('rewards').get();
    final redemptions = await _firestore
        .collection('reward_redemptions')
        .where('userId', isEqualTo: user.uid)
        .get();

    final redeemedRewardIds = redemptions.docs
        .map((d) => d.data()['rewardId'] as String? ?? '')
        .toSet();

    final suggestions = <SmartRewardSuggestion>[];

    for (final doc in rewards.docs) {
      final data = doc.data();
      if (!(data['tersedia'] ?? false)) continue;

      final rewardId = doc.id;
      final rewardName = data['nama'] ?? 'Reward';
      final poinDibutuhkan = data['poinDibutuhkan'] as int? ?? 0;
      final kategori = (data['kategori'] as String? ?? '').toLowerCase();

      double relevanceScore = 0.5;
      final reasons = <String>[];

      if (redeemedRewardIds.contains(rewardId)) {
        relevanceScore -= 0.2;
        reasons.add('Sudah pernah ditukar');
      }

      if (profile.favoriteCategories.any((c) => kategori.contains(c.toLowerCase()))) {
        relevanceScore += 0.25;
        reasons.add('Sesuai dengan preferensimu');
      }

      final isAffordable = user.poin >= poinDibutuhkan;
      if (isAffordable) {
        relevanceScore += 0.2;
        reasons.add('Poinmu cukup!');
      } else {
        final selisih = poinDibutuhkan - user.poin;
        if (selisih <= 50) {
          relevanceScore += 0.15;
          reasons.add('Kurang $selisih poin lagi');
        }
      }

      if (profile.frequencyLast30Days > 5 && poinDibutuhkan >= 200) {
        relevanceScore += 0.1;
        reasons.add('Untuk member setia');
      }

      if (profile.totalRedemptions == 0 && poinDibutuhkan <= 100 && isAffordable) {
        relevanceScore += 0.2;
        reasons.add('Cocok untuk penukaran pertama');
      }

      suggestions.add(SmartRewardSuggestion(
        rewardId: rewardId,
        rewardName: rewardName,
        pointsRequired: poinDibutuhkan,
        userPoints: user.poin,
        relevanceScore: relevanceScore.clamp(0.0, 1.0),
        reason: reasons.isNotEmpty ? reasons.first : 'Rekomendasi untukmu',
        isAffordable: isAffordable,
      ));
    }

    suggestions.sort((a, b) => b.relevanceScore.compareTo(a.relevanceScore));
    return suggestions.take(5).toList();
  }

  Future<List<SmartRewardSuggestion>> getBestValueSuggestions(UserModel user) async {
    final rewards = await _firestore.collection('rewards').get();
    final suggestions = <SmartRewardSuggestion>[];

    for (final doc in rewards.docs) {
      final data = doc.data();
      if (!(data['tersedia'] ?? false)) continue;

      final poinDibutuhkan = data['poinDibutuhkan'] as int? ?? 0;
      final nama = data['nama'] ?? 'Reward';
      final isAffordable = user.poin >= poinDibutuhkan;

      double valueScore = 0;
      if (isAffordable) {
        valueScore = (poinDibutuhkan > 0) ? (100.0 / poinDibutuhkan) : 0;
      } else {
        valueScore = (user.poin > 0) ? (poinDibutuhkan / user.poin) * 0.5 : 0;
      }

      suggestions.add(SmartRewardSuggestion(
        rewardId: doc.id,
        rewardName: nama,
        pointsRequired: poinDibutuhkan,
        userPoints: user.poin,
        relevanceScore: valueScore.clamp(0.0, 1.0),
        reason: isAffordable ? 'Value terbaik untuk poinmu' : 'Hampir terjangkau',
        isAffordable: isAffordable,
      ));
    }

    suggestions.sort((a, b) => b.relevanceScore.compareTo(a.relevanceScore));
    return suggestions.take(5).toList();
  }
}
