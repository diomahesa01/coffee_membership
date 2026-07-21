import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../config/app_config.dart';
import '../../analytics/models/analytics_models.dart';
import '../../analytics/services/analytics_service.dart';
import '../models/ai_insights_models.dart';

class AIInsightsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AnalyticsService _analyticsService = AnalyticsService();

  Future<List<BusinessInsight>> getBusinessInsights() async {
    final insights = <BusinessInsight>[];

    final summary = await _analyticsService.getSummary();
    final retention = await _analyticsService.getRetentionAnalytics();
    final segments = await _analyticsService.getCustomerSegments();
    final campaignAnalytics = await _analyticsService.getCampaignAnalytics();
    final kpis = await _analyticsService.getOperationalKPIs();

    if (retention.churnedCustomers > 10) {
      final churnRate = retention.churnRate.toStringAsFixed(1);
      insights.add(BusinessInsight(
        id: 'high_churn',
        type: 'warning',
        title: 'Tingkat Churn Tinggi',
        description: '$churnRate% pelanggan ($churnRate aktif dalam 3 bulan terakhir. Perlu strategi retensi.',
        severity: 0.8,
        category: 'retention',
        recommendation: 'Aktifkan kampanye re-engagement dengan reward khusus untuk pelanggan yang tidak aktif.',
        metrics: {'churnRate': retention.churnRate, 'churnedCustomers': retention.churnedCustomers, 'activeMembers': retention.activeMembers},
      ));
    }

    if (segments.isNotEmpty && segments[0].customerCount > 0) {
      final highValue = segments[0];
      if (highValue.averageSpending > 0) {
        insights.add(BusinessInsight(
          id: 'high_value_segment',
          type: 'opportunity',
          title: 'Segmen High Value Teridentifikasi',
          description: '${highValue.customerCount} pelanggan high value dengan rata-rata spending ${_formatRupiah(highValue.averageSpending.toInt())}.',
          severity: 0.7,
          category: 'segmentation',
          recommendation: 'Buat program loyalitas eksklusif untuk pelanggan high value untuk meningkatkan retensi.',
          metrics: {'count': highValue.customerCount, 'avgSpending': highValue.averageSpending, 'avgPoints': highValue.averagePoints},
        ));
      }
    }

    if (campaignAnalytics.isNotEmpty) {
      final sorted = List<CampaignAnalytics>.from(campaignAnalytics)
        ..sort((a, b) => a.conversionRate.compareTo(b.conversionRate));

      if (sorted.first.conversionRate < 10) {
        insights.add(BusinessInsight(
          id: 'low_campaign_performance',
          type: 'warning',
          title: 'Kampanye Kurang Efektif',
          description: '"${sorted.first.name}" memiliki conversion rate hanya ${sorted.first.conversionRate.toStringAsFixed(1)}%.',
          severity: 0.6,
          category: 'campaign',
          recommendation: 'Evaluasi audiens target dan reward yang ditawarkan untuk kampanye dengan performa rendah.',
          metrics: {'campaignName': sorted.first.name, 'conversionRate': sorted.first.conversionRate, 'redemptions': sorted.first.totalRedemptions},
        ));
      }

      final best = sorted.last;
      if (best.conversionRate > 30) {
        insights.add(BusinessInsight(
          id: 'top_campaign',
          type: 'opportunity',
          title: 'Kampanye Sukses',
          description: '"${best.name}" memiliki conversion rate ${best.conversionRate.toStringAsFixed(1)}%. Pelajari pola keberhasilannya.',
          severity: 0.7,
          category: 'campaign',
          recommendation: 'Analisis faktor kesuksesan kampanye "${best.name}" untuk diterapkan di kampanye mendatang.',
          metrics: {'campaignName': best.name, 'conversionRate': best.conversionRate, 'revenue': best.totalRevenueGenerated},
        ));
      }
    }

    if (kpis.membershipGrowthRate < 0) {
      insights.add(BusinessInsight(
        id: 'negative_growth',
        type: 'warning',
        title: 'Pertumbuhan Member Negatif',
        description: 'Jumlah member baru menurun ${kpis.membershipGrowthRate.toStringAsFixed(1)}% bulan ini.',
        severity: 0.75,
        category: 'growth',
        recommendation: 'Aktifkan program referral dengan reward yang lebih menarik untuk mendorong pendaftaran baru.',
        metrics: {'growthRate': kpis.membershipGrowthRate},
      ));
    }

    if (kpis.lowStockRewards > 0) {
      insights.add(BusinessInsight(
        id: 'low_stock',
        type: 'info',
        title: 'Stok Reward Menipis',
        description: '${kpis.lowStockRewards} reward hampir habis. Segera lakukan restock.',
        severity: 0.5,
        category: 'inventory',
        recommendation: 'Review stok reward dan tambah inventaris sebelum kehabisan.',
        metrics: {'lowStockCount': kpis.lowStockRewards},
      ));
    }

    if (summary.totalMembers > 0 && retention.repeatPurchaseRate < 30) {
      insights.add(BusinessInsight(
        id: 'low_repeat_rate',
        type: 'warning',
        title: 'Repeat Purchase Rate Rendah',
        description: 'Hanya ${retention.repeatPurchaseRate.toStringAsFixed(1)}% pelanggan melakukan pembelian ulang.',
        severity: 0.7,
        category: 'retention',
        recommendation: 'Tingkatkan engagement dengan program stamp card dan challenge untuk mendorong kunjungan ulang.',
        metrics: {'repeatRate': retention.repeatPurchaseRate, 'totalCustomers': retention.totalRepeatCustomers + retention.totalOneTimeCustomers},
      ));
    }

    insights.sort((a, b) => b.severity.compareTo(a.severity));
    return insights;
  }

  Future<List<ChurnPrediction>> getChurnPredictions() async {
    final predictions = <ChurnPrediction>[];
    final now = DateTime.now();
    const churnThreshold = 30;

    final users = await _firestore.collection('users').get();
    for (final userDoc in users.docs) {
      final uid = userDoc.id;
      final userData = userDoc.data();

      final transactions = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (transactions.docs.isEmpty) continue;

      final lastTx = (transactions.docs.first.data()['createdAt'] as Timestamp?)?.toDate();
      if (lastTx == null) continue;

      final daysSinceLastVisit = now.difference(lastTx).inDays;
      if (daysSinceLastVisit < churnThreshold) continue;

      final nama = userData['nama'] ?? 'Unknown';
      final totalTx = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: uid)
          .get();

      final frequency = totalTx.docs.length;
      double probability;
      String riskLevel;
      String action;

      if (daysSinceLastVisit > 60) {
        probability = 0.85;
        riskLevel = 'High';
        action = 'Kirimkan promo spesial untuk menarik kembali pelanggan';
      } else if (daysSinceLastVisit > 45) {
        probability = 0.65;
        riskLevel = 'Medium';
        action = 'Kirimkan notifikasi dengan reward eksklusif';
      } else {
        probability = 0.4;
        riskLevel = 'Low';
        action = 'Kirimkan reminder tentang poin yang tersedia';
      }

      if (frequency > 5) {
        probability = (probability - 0.15).clamp(0.0, 1.0);
        if (riskLevel == 'High') riskLevel = 'Medium';
      }

      predictions.add(ChurnPrediction(
        userId: uid,
        customerName: nama,
        churnProbability: probability,
        daysSinceLastVisit: daysSinceLastVisit,
        riskLevel: riskLevel,
        suggestedAction: action,
      ));
    }

    predictions.sort((a, b) => b.churnProbability.compareTo(a.churnProbability));
    return predictions.take(20).toList();
  }

  Future<RevenueForecast> getRevenueForecast() async {
    final dailyData = await _analyticsService.getDailyRevenue(30);

    double avgDailyRevenue = 0;
    if (dailyData.isNotEmpty) {
      avgDailyRevenue = dailyData.fold<double>(0, (sum, d) => sum + d.revenue) / dailyData.length;
    }

    final predictedNextMonth = avgDailyRevenue * 30;
    final stdDev = dailyData.isNotEmpty
        ? _calculateStdDev(dailyData.map((d) => d.revenue.toDouble()).toList())
        : predictedNextMonth * 0.2;

    return RevenueForecast(
      period: DateTime.now().add(const Duration(days: 30)),
      predictedRevenue: predictedNextMonth,
      lowerBound: (predictedNextMonth - stdDev * 1.96).clamp(0, double.infinity),
      upperBound: predictedNextMonth + stdDev * 1.96,
      confidenceLevel: 0.95,
    );
  }

  double _calculateStdDev(List<double> values) {
    if (values.isEmpty) return 0;
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance = values.map((v) => (v - mean) * (v - mean)).reduce((a, b) => a + b) / values.length;
    return variance;
  }

  Future<List<CampaignSuggestion>> getSmartCampaignSuggestions() async {
    final suggestions = <CampaignSuggestion>[];
    final now = DateTime.now();
    final threeMonthsAgo = DateTime(now.year, now.month - 3, 1);

    final users = await _firestore.collection('users').get();
    final totalMembers = users.docs.where((d) => d.data()['isMember'] == true).length;

    final recentTx = await _firestore
        .collection('transactions')
        .where('createdAt', isGreaterThanOrEqualTo: threeMonthsAgo)
        .get();

    final activeBuyers = recentTx.docs
        .map((d) => d.data()['userId'] as String?)
        .where((u) => u != null)
        .toSet()
        .length;

    suggestions.add(CampaignSuggestion(
      name: 'Reaktivasi Member Tidak Aktif',
      description: 'Targetkan member yang tidak bertransaksi >30 hari dengan reward khusus',
      targetSegment: 'Inactive Members',
      estimatedReach: (totalMembers - activeBuyers).clamp(0, totalMembers),
      rewardType: 'discount',
      predictedEffectiveness: 0.35,
      rationale: '${totalMembers - activeBuyers} member tidak aktif dalam 3 bulan terakhir',
      estimatedCost: 5000000,
    ));

    final highSpenders = users.docs.where((d) {
      final total = d.data()['totalTransaksi'] as int? ?? 0;
      return total >= AppConfig.goldThreshold;
    }).length;

    suggestions.add(CampaignSuggestion(
      name: 'VIP Exclusive Event',
      description: 'Undangan eksklusif untuk member Gold & Platinum',
      targetSegment: 'High Value',
      estimatedReach: highSpenders,
      rewardType: 'experience',
      predictedEffectiveness: 0.6,
      rationale: '$highSpenders member high-value yang perlu di-retain',
      estimatedCost: 8000000,
    ));

    final newMembers = users.docs.where((d) {
      final createdAt = d.data()['createdAt'];
      if (createdAt == null) return false;
      return (createdAt as Timestamp).toDate().isAfter(threeMonthsAgo);
    }).length;

    suggestions.add(CampaignSuggestion(
      name: 'Welcome Boost',
      description: 'Dorong pembelian pertama member baru dengan poin bonus',
      targetSegment: 'New Members',
      estimatedReach: newMembers,
      rewardType: 'points_bonus',
      predictedEffectiveness: 0.5,
      rationale: '$newMembers member baru perlu diaktivasi',
      estimatedCost: 3000000,
    ));

    final segments = await _analyticsService.getCustomerSegments();
    final occasionalCount = segments.length > 2 ? segments[2].customerCount : 0;

    suggestions.add(CampaignSuggestion(
      name: 'Upsell Occasional ke Regular',
      description: 'Dorong pelanggan occasional menjadi regular dengan reward bertahap',
      targetSegment: 'Occasional',
      estimatedReach: occasionalCount,
      rewardType: 'stamp_card',
      predictedEffectiveness: 0.4,
      rationale: '$occasionalCount pelanggan occasional siap di-upsell',
      estimatedCost: 4000000,
    ));

    return suggestions;
  }
}

String _formatRupiah(int angka) {
  final result = angka.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
  return 'Rp $result';
}
