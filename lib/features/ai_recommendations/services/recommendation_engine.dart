import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/user_model.dart';
import '../../../config/app_config.dart';
import '../models/recommendation_models.dart';

class RecommendationEngine {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<CustomerPreferenceProfile> buildProfile(UserModel user) async {
    final uid = user.uid;

    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    final recentTx = await _firestore
        .collection('transactions')
        .where('userId', isEqualTo: uid)
        .where('createdAt', isGreaterThanOrEqualTo: thirtyDaysAgo)
        .get();

    final totalTx = await _firestore
        .collection('transactions')
        .where('userId', isEqualTo: uid)
        .get();

    final frequencyLast30Days = recentTx.docs.length;
    int totalSpend = 0;
    final categoryCount = <String, int>{};

    for (final doc in recentTx.docs) {
      final data = doc.data();
      totalSpend += (data['grandTotal'] ?? 0) as int;
      final items = data['items'] as List<dynamic>? ?? [];
      for (final item in items) {
        final name = (item as Map<String, dynamic>)['menuName'] as String? ?? '';
        if (name.isNotEmpty) {
          final cat = _inferCategory(name);
          categoryCount[cat] = (categoryCount[cat] ?? 0) + 1;
        }
      }
    }

    final avgOrderValue = frequencyLast30Days > 0 ? (totalSpend / frequencyLast30Days) : 0.0;

    final sortedCategories = categoryCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final favoriteCategories = sortedCategories.take(3).map((e) => e.key).toList();

    DateTime? lastTxDate;
    if (totalTx.docs.isNotEmpty) {
      final docs = totalTx.docs.toList()
        ..sort((a, b) {
          final ta = (a.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000);
          final tb = (b.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000);
          return tb.compareTo(ta);
        });
      lastTxDate = (docs.first.data()['createdAt'] as Timestamp?)?.toDate();
    }

    final daysSinceLastVisit = lastTxDate != null ? now.difference(lastTxDate).inDays : 999;
    final isAtRisk = daysSinceLastVisit > 30 && daysSinceLastVisit < 90;

    final hasBirthdayThisMonth = _checkBirthdayThisMonth(user.tanggalLahir);

    final totalRedemptions = (await _firestore
            .collection('reward_redemptions')
            .where('userId', isEqualTo: uid)
            .get())
        .docs
        .length;

    return CustomerPreferenceProfile(
      userId: uid,
      preferredCategory: favoriteCategories.isNotEmpty ? favoriteCategories.first : 'Coffee',
      averageOrderValue: avgOrderValue,
      frequencyLast30Days: frequencyLast30Days,
      preferredTier: user.level,
      favoriteCategories: favoriteCategories,
      totalPoints: user.poin,
      totalRedemptions: totalRedemptions,
      hasBirthdayThisMonth: hasBirthdayThisMonth,
      daysSinceLastVisit: daysSinceLastVisit,
      isAtRisk: isAtRisk,
    );
  }

  bool _checkBirthdayThisMonth(DateTime? birthDate) {
    if (birthDate == null) return false;
    final now = DateTime.now();
    return birthDate.month == now.month;
  }

  String _inferCategory(String menuName) {
    final lower = menuName.toLowerCase();
    if (lower.contains('kopi') || lower.contains('coffee') || lower.contains('latte') || lower.contains('cappuccino') || lower.contains('espresso') || lower.contains('americano') || lower.contains('mocha') || lower.contains('frappe')) {
      return 'Coffee';
    }
    if (lower.contains('teh') || lower.contains('tea') || lower.contains('matcha') || lower.contains('chai')) {
      return 'Tea';
    }
    if (lower.contains('makan') || lower.contains('food') || lower.contains('sandwich') || lower.contains('roti') || lower.contains('cake') || lower.contains('pastry') || lower.contains('croissant') || lower.contains('nasi')) {
      return 'Food';
    }
    if (lower.contains('jus') || lower.contains('juice') || lower.contains('smoothie') || lower.contains('soda') || lower.contains('mineral')) {
      return 'Beverage';
    }
    return 'Other';
  }

  Future<List<RecommendedItem>> getPersonalizedPromotions(UserModel user) async {
    final profile = await buildProfile(user);
    final promos = await _firestore.collection('promos').get();
    final now = DateTime.now();

    final recommendations = <RecommendedItem>[];
    for (final doc in promos.docs) {
      final data = doc.data();
      if (!(data['aktif'] ?? false)) continue;

      final mulai = (data['tanggalMulai'] as Timestamp?)?.toDate();
      final selesai = (data['tanggalSelesai'] as Timestamp?)?.toDate();
      if (mulai == null || selesai == null) continue;
      if (now.isBefore(mulai) || now.isAfter(selesai)) continue;

      double score = 0.5;
      final kategori = (data['kategori'] as String? ?? '').toLowerCase();

      if (profile.favoriteCategories.any((c) => kategori.contains(c.toLowerCase()))) {
        score += 0.3;
      }

      if (profile.daysSinceLastVisit > 14) {
        score += 0.15;
      }

      if (profile.preferredTier == 'Platinum' || profile.preferredTier == 'Gold') {
        score += 0.1;
      }

      recommendations.add(RecommendedItem(
        id: doc.id,
        title: data['judul'] ?? 'Promo',
        subtitle: data['deskripsi'] ?? '',
        type: 'promo',
        score: score,
        metadata: {'kategori': kategori},
      ));
    }

    recommendations.sort((a, b) => b.score.compareTo(a.score));
    return recommendations.take(5).toList();
  }

  Future<List<RecommendedItem>> getPersonalizedRewards(UserModel user) async {
    final profile = await buildProfile(user);
    final rewards = await _firestore.collection('rewards').get();

    final recommendations = <RecommendedItem>[];
    for (final doc in rewards.docs) {
      final data = doc.data();
      if (!(data['tersedia'] ?? false)) continue;

      final poinDibutuhkan = data['poinDibutuhkan'] as int? ?? 0;
      double score = 0.5;

      if (user.poin >= poinDibutuhkan) {
        score += 0.2;
      }

      final totalPoin = user.poin;
      if (totalPoin >= poinDibutuhkan * 0.8 && totalPoin < poinDibutuhkan) {
        score += 0.15;
      }

      if (profile.totalRedemptions == 0 && poinDibutuhkan <= 100) {
        score += 0.2;
      }

      final kategori = (data['kategori'] as String? ?? '').toLowerCase();
      if (profile.favoriteCategories.any((c) => kategori.contains(c.toLowerCase()))) {
        score += 0.1;
      }

      recommendations.add(RecommendedItem(
        id: doc.id,
        title: data['nama'] ?? 'Reward',
        subtitle: '${data['deskripsi'] ?? ''} — $poinDibutuhkan poin',
        type: 'reward',
        score: score,
        metadata: {'poinDibutuhkan': poinDibutuhkan, 'kategori': kategori},
      ));
    }

    recommendations.sort((a, b) => b.score.compareTo(a.score));
    return recommendations.take(5).toList();
  }

  Future<List<RecommendedItem>> getSeasonalRecommendations(UserModel user) async {
    final now = DateTime.now();
    final items = <RecommendedItem>[];

    if (_checkBirthdayThisMonth(user.tanggalLahir)) {
      items.add(RecommendedItem(
        id: 'birthday_month',
        title: 'Birthday Month Special',
        subtitle: 'Nikmati reward spesial di bulan ulang tahunmu!',
        type: 'seasonal',
        score: 1.0,
        metadata: {'action': 'reward'},
      ));
    }

    final month = now.month;
    if (month == 12 || month == 1) {
      items.add(RecommendedItem(
        id: 'seasonal_holiday',
        title: 'Holiday Special',
        subtitle: 'Minuman musiman spesial hanya untuk member',
        type: 'seasonal',
        score: 0.9,
        metadata: {'action': 'promo'},
      ));
    } else if (month >= 3 && month <= 5) {
      items.add(RecommendedItem(
        id: 'seasonal_spring',
        title: 'Spring Collection',
        subtitle: 'Coba varian baru kami di musim semi',
        type: 'seasonal',
        score: 0.9,
        metadata: {'action': 'menu'},
      ));
    } else if (month >= 6 && month <= 8) {
      items.add(RecommendedItem(
        id: 'seasonal_summer',
        title: 'Summer Coolers',
        subtitle: 'Minuman segar untuk hari yang panas',
        type: 'seasonal',
        score: 0.9,
        metadata: {'action': 'menu'},
      ));
    }

    if (user.poin >= AppConfig.birthdayBonusPoints) {
      items.add(RecommendedItem(
        id: 'unlock_reward',
        title: 'Rewards Menunggumu!',
        subtitle: 'Kamu punya ${user.poin} poin — tukarkan sekarang!',
        type: 'seasonal',
        score: 0.85,
        metadata: {'action': 'reward'},
      ));
    }

    return items;
  }

  Future<List<PersonalizedSection>> getPersonalizedHomeContent(UserModel user) async {
    final sections = <PersonalizedSection>[];

    final seasonalItems = await getSeasonalRecommendations(user);
    if (seasonalItems.isNotEmpty) {
      sections.add(PersonalizedSection(
        title: 'For You',
        subtitle: 'Rekomendasi khusus untukmu',
        items: seasonalItems,
        sectionType: 'seasonal',
      ));
    }

    final promoItems = await getPersonalizedPromotions(user);
    if (promoItems.isNotEmpty) {
      sections.add(PersonalizedSection(
        title: 'Promo Terbaik',
        subtitle: 'Berdasarkan preferensimu',
        items: promoItems,
        sectionType: 'promo',
      ));
    }

    return sections;
  }
}
