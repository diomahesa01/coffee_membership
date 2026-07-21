import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/feature_flag_model.dart';

class FeatureFlagService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Map<String, bool> _localCache = {};

  static const String collectionName = 'feature_flags';

  Future<bool> isEnabled(String flagKey) async {
    if (_localCache.containsKey(flagKey)) {
      return _localCache[flagKey]!;
    }

    try {
      final doc = await _firestore.collection(collectionName).doc(flagKey).get();
      if (!doc.exists) return false;

      final flag = FeatureFlag.fromFirestore(doc.data()!, doc.id);

      if (!flag.enabled) {
        _localCache[flagKey] = false;
        return false;
      }

      if (flag.rolloutPercentage < 100) {
        final hash = flagKey.hashCode;
        final inRollout = (hash.abs() % 100) < flag.rolloutPercentage;
        _localCache[flagKey] = inRollout;
        return inRollout;
      }

      _localCache[flagKey] = true;
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> setFlag(FeatureFlag flag) async {
    await _firestore.collection(collectionName).doc(flag.key).set(flag.toFirestore());
    _localCache[flag.key] = flag.enabled;
  }

  Future<List<FeatureFlag>> getAllFlags() async {
    final snapshot = await _firestore.collection(collectionName).get();
    return snapshot.docs
        .map((d) => FeatureFlag.fromFirestore(d.data(), d.id))
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));
  }

  Stream<FeatureFlag?> watchFlag(String flagKey) {
    return _firestore.collection(collectionName).doc(flagKey).snapshots().map((doc) {
      if (!doc.exists) return null;
      return FeatureFlag.fromFirestore(doc.data()!, doc.id);
    });
  }

  void invalidateCache() => _localCache.clear();

  void invalidate(String flagKey) => _localCache.remove(flagKey);

  Future<void> seedDefaultFlags() async {
    const defaults = {
      'ai_recommendations': true,
      'smart_reward_suggestions': true,
      'predictive_notifications': true,
      'ai_insights': true,
      'smart_campaign_engine': true,
      'predictive_analytics': true,
    };

    for (final entry in defaults.entries) {
      final doc = await _firestore.collection(collectionName).doc(entry.key).get();
      if (!doc.exists) {
        await setFlag(FeatureFlag(
          key: entry.key,
          enabled: entry.value,
          rolloutPercentage: 100,
          description: _defaultDescription(entry.key),
          updatedAt: DateTime.now(),
        ));
      }
    }
  }

  String _defaultDescription(String key) {
    switch (key) {
      case 'ai_recommendations':
        return 'Enable personalized AI recommendations on home screen';
      case 'smart_reward_suggestions':
        return 'Enable smart reward suggestions for members';
      case 'predictive_notifications':
        return 'Enable predictive notifications (churn, reminders, upgrades)';
      case 'ai_insights':
        return 'Enable AI business insights in admin panel';
      case 'smart_campaign_engine':
        return 'Enable AI-assisted campaign suggestions';
      case 'predictive_analytics':
        return 'Enable predictive analytics (churn prediction, revenue forecast)';
      default:
        return '';
    }
  }
}
