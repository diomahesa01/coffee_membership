import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/analytics_models.dart';

class AnalyticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<AnalyticsSummary> getSummary() async {
    final allUsers = await _firestore.collection('users').get();
    final members = allUsers.docs.where((d) => d.data()['isMember'] == true);

    int totalPoin = 0;
    int totalTransaksi = 0;
    int totalRevenue = 0;
    for (final doc in members) {
      totalPoin += (doc.data()['poin'] as int? ?? 0);
      totalTransaksi += (doc.data()['totalTransaksi'] as int? ?? 0);
    }
    totalRevenue = totalTransaksi;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startOfMonth = DateTime(now.year, now.month, 1);
    final todayTx = await _firestore
        .collection('transactions')
        .where('createdAt', isGreaterThanOrEqualTo: startOfDay)
        .get();

    final monthTx = await _firestore
        .collection('transactions')
        .where('createdAt', isGreaterThanOrEqualTo: startOfMonth)
        .get();

    int todayRevenue = 0;
    for (final doc in todayTx.docs) {
      todayRevenue += (doc.data()['grandTotal'] ?? 0) as int;
    }

    int monthRevenue = 0;
    for (final doc in monthTx.docs) {
      monthRevenue += (doc.data()['grandTotal'] ?? 0) as int;
    }

    final newMembersThisMonth = allUsers.docs.where((d) {
      final createdAt = d.data()['createdAt'];
      if (createdAt == null) return false;
      final date = (createdAt as Timestamp).toDate();
      return date.isAfter(startOfMonth);
    }).length;

    final promos = await _firestore.collection('promos').get();
    final activePromos = promos.docs.where((doc) {
      final d = doc.data();
      if (!(d['aktif'] ?? false)) return false;
      final mulai = (d['tanggalMulai'] as Timestamp?)?.toDate();
      final selesai = (d['tanggalSelesai'] as Timestamp?)?.toDate();
      if (mulai == null || selesai == null) return false;
      return now.isAfter(mulai) && now.isBefore(selesai);
    }).length;

    final challenges = await _firestore.collection('challenges').get();
    final activeChallenges = challenges.docs.where((doc) {
      final d = doc.data();
      if (!(d['aktif'] ?? false)) return false;
      final mulai = (d['tanggalMulai'] as Timestamp?)?.toDate();
      final selesai = (d['tanggalSelesai'] as Timestamp?)?.toDate();
      if (mulai == null || selesai == null) return false;
      return now.isAfter(mulai) && now.isBefore(selesai);
    }).length;

    final redemptions = await _firestore.collection('reward_redemptions').get();
    final monthRedemptions = redemptions.docs.where((d) {
      final t = d.data()['createdAt'];
      if (t == null) return false;
      return (t as Timestamp).toDate().isAfter(startOfMonth);
    }).length;

    return AnalyticsSummary(
      totalAccounts: allUsers.docs.length,
      totalMembers: members.length,
      totalPoints: totalPoin,
      totalTransactions: totalTransaksi,
      activePromos: activePromos,
      activeChallenges: activeChallenges,
      todayTransactions: todayTx.docs.length,
      todayRevenue: todayRevenue,
      monthTransactions: monthTx.docs.length,
      monthRevenue: monthRevenue,
      totalRevenue: totalRevenue,
      rewardRedemptions: monthRedemptions,
      newMembersThisMonth: newMembersThisMonth,
    );
  }

  Future<RevenueReport> getRevenueReport() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final startOfMonth = DateTime(now.year, now.month, 1);
    final startOfPrevMonth = DateTime(now.year, now.month - 1, 1);
    final endOfPrevMonth = DateTime(now.year, now.month, 1);

    final allTx = await _firestore.collection('transactions').get();
    final allOrders = allTx.docs;

    int totalOrders = allOrders.length;
    int totalRevenue = 0;
    for (final doc in allOrders) {
      totalRevenue += (doc.data()['grandTotal'] ?? 0) as int;
    }

    final dailyOrders = allOrders.where((d) {
      final t = d.data()['createdAt'];
      return t != null && (t as Timestamp).toDate().isAfter(startOfDay);
    }).length;

    final weeklyOrders = allOrders.where((d) {
      final t = d.data()['createdAt'];
      return t != null && (t as Timestamp).toDate().isAfter(startOfWeekDate);
    }).length;

    int dailyRevenue = 0;
    int weeklyRevenue = 0;
    int monthlyRevenue = 0;
    int prevMonthRevenue = 0;

    for (final doc in allOrders) {
      final t = doc.data()['createdAt'];
      if (t == null) continue;
      final date = (t as Timestamp).toDate();
      final gt = (doc.data()['grandTotal'] ?? 0) as int;

      if (date.isAfter(startOfDay)) dailyRevenue += gt;
      if (date.isAfter(startOfWeekDate)) weeklyRevenue += gt;
      if (date.isAfter(startOfMonth)) monthlyRevenue += gt;
      if (date.isAfter(startOfPrevMonth) && date.isBefore(endOfPrevMonth)) {
        prevMonthRevenue += gt;
      }
    }

    double growthPercent = 0;
    if (prevMonthRevenue > 0) {
      growthPercent = ((monthlyRevenue - prevMonthRevenue) / prevMonthRevenue) * 100;
    }

    final avgOrderValue = totalOrders > 0 ? totalRevenue ~/ totalOrders : 0;

    return RevenueReport(
      dailyRevenue: dailyRevenue,
      weeklyRevenue: weeklyRevenue,
      monthlyRevenue: monthlyRevenue,
      previousMonthRevenue: prevMonthRevenue,
      revenueGrowthPercent: growthPercent,
      averageOrderValue: avgOrderValue,
      totalOrders: totalOrders,
      dailyOrders: dailyOrders,
      weeklyOrders: weeklyOrders,
    );
  }

  Future<List<CampaignAnalytics>> getCampaignAnalytics() async {
    final promos = await _firestore.collection('promos').get();
    final redemptions = await _firestore.collection('reward_redemptions').get();

    final campaignMetrics = <CampaignAnalytics>[];

    for (final doc in promos.docs) {
      final data = doc.data();
      final promoRedemptions = redemptions.docs.where((r) {
        return r.data()['promotionId'] == doc.id;
      });

      final uniqueCustomers = promoRedemptions
          .map((r) => r.data()['userId'] as String?)
          .where((u) => u != null)
          .toSet()
          .length;

      final mulai = (data['tanggalMulai'] as Timestamp?)?.toDate();
      final selesai = (data['tanggalSelesai'] as Timestamp?)?.toDate();
      final daysActive = mulai != null && selesai != null
          ? selesai.difference(mulai).inDays
          : 0;

      final totalRevenue = promoRedemptions.fold<int>(0, (sum, r) {
        return sum + ((r.data()['grandTotal'] ?? 0) as int);
      });

      final totalViews = promoRedemptions.length;
      final conversionRate = totalViews > 0
          ? (uniqueCustomers / totalViews) * 100
          : 0.0;

      campaignMetrics.add(CampaignAnalytics(
        campaignId: doc.id,
        name: data['judul'] ?? 'Unknown',
        type: data['kategori'] ?? 'promo',
        totalRedemptions: promoRedemptions.length,
        uniqueCustomers: uniqueCustomers,
        totalRevenueGenerated: totalRevenue,
        conversionRate: conversionRate,
        daysActive: daysActive,
        isActive: data['aktif'] ?? false,
      ));
    }

    campaignMetrics.sort((a, b) => b.totalRedemptions.compareTo(a.totalRedemptions));
    return campaignMetrics;
  }

  Future<RetentionAnalytics> getRetentionAnalytics() async {
    final allUsers = await _firestore.collection('users').get();
    final allTx = await _firestore.collection('transactions').get();

    final now = DateTime.now();
    final threeMonthsAgo = DateTime(now.year, now.month - 3, 1);
    final startOfMonth = DateTime(now.year, now.month, 1);

    final customerTxCount = <String, int>{};
    final customerTxDates = <String, List<DateTime>>{};

    for (final doc in allTx.docs) {
      final uid = doc.data()['userId'] as String?;
      if (uid == null) continue;
      customerTxCount[uid] = (customerTxCount[uid] ?? 0) + 1;
      final t = doc.data()['createdAt'];
      if (t != null) {
        customerTxDates.putIfAbsent(uid, () => []);
        customerTxDates[uid]!.add((t as Timestamp).toDate());
      }
    }

    int repeatCustomers = 0;
    int oneTimeCustomers = 0;
    int churnedCustomers = 0;
    int newThisMonth = 0;
    int returningThisMonth = 0;

    for (final doc in allUsers.docs) {
      final uid = doc.id;
      final txCount = customerTxCount[uid] ?? 0;

      if (txCount >= 2) repeatCustomers++;
      if (txCount == 1) oneTimeCustomers++;

      final dates = customerTxDates[uid] ?? [];
      final hasRecentTx = dates.any((d) => d.isAfter(threeMonthsAgo));
      if (!hasRecentTx && txCount > 0) churnedCustomers++;

      final createdAt = doc.data()['createdAt'];
      if (createdAt != null && (createdAt as Timestamp).toDate().isAfter(startOfMonth)) {
        newThisMonth++;
      }

      final hasTxThisMonth = dates.any((d) => d.isAfter(startOfMonth));
      if (hasTxThisMonth && txCount > 1) returningThisMonth++;
    }

    final totalCustomers = repeatCustomers + oneTimeCustomers;
    final repeatRate = totalCustomers > 0
        ? (repeatCustomers / totalCustomers) * 100
        : 0.0;

    final allMemberCount = allUsers.docs.where((d) => d.data()['isMember'] == true).length;
    final activeMembers = allUsers.docs.where((d) {
      final dates = customerTxDates[d.id] ?? [];
      return dates.any((dt) => dt.isAfter(threeMonthsAgo));
    }).length;

    double avgInterval = 0;
    int intervalCount = 0;
    for (final dates in customerTxDates.values) {
      if (dates.length >= 2) {
        final sorted = dates..sort();
        for (int i = 1; i < sorted.length; i++) {
          avgInterval += sorted[i].difference(sorted[i - 1]).inDays;
          intervalCount++;
        }
      }
    }
    if (intervalCount > 0) avgInterval /= intervalCount;

    return RetentionAnalytics(
      repeatPurchaseRate: repeatRate,
      totalRepeatCustomers: repeatCustomers,
      totalOneTimeCustomers: oneTimeCustomers,
      churnedCustomers: churnedCustomers,
      churnRate: totalCustomers > 0
          ? (churnedCustomers / totalCustomers) * 100
          : 0,
      averagePurchaseInterval: avgInterval,
      activeMembers: activeMembers,
      inactiveMembers: allMemberCount - activeMembers,
      newCustomersThisMonth: newThisMonth,
      returningCustomersThisMonth: returningThisMonth,
    );
  }

  Future<List<CustomerSegment>> getCustomerSegments() async {
    final allUsers = await _firestore.collection('users').get();
    final allTx = await _firestore.collection('transactions').get();

    final customerSpending = <String, int>{};
    final customerTxCount = <String, int>{};

    for (final doc in allTx.docs) {
      final uid = doc.data()['userId'] as String?;
      if (uid == null) continue;
      customerTxCount[uid] = (customerTxCount[uid] ?? 0) + 1;
      customerSpending[uid] = (customerSpending[uid] ?? 0) + (doc.data()['grandTotal'] ?? 0) as int;
    }

    List<MapEntry<String, Map<String, dynamic>>> customerMetrics = [];
    for (final doc in allUsers.docs) {
      final uid = doc.id;
      final data = doc.data();
      customerMetrics.add(MapEntry(uid, {
        'nama': data['nama'] ?? '',
        'spending': customerSpending[uid] ?? 0,
        'txCount': customerTxCount[uid] ?? 0,
        'poin': data['poin'] ?? 0,
        'level': data['level'] ?? 'Bronze',
        'isMember': data['isMember'] ?? false,
      }));
    }

    final highValue = customerMetrics.where((e) =>
        (e.value['spending'] as int) >= 2000000).toList();
    final regular = customerMetrics.where((e) {
      final s = e.value['spending'] as int;
      return s >= 500000 && s < 2000000;
    }).toList();
    final occasional = customerMetrics.where((e) {
      final s = e.value['spending'] as int;
      return s > 0 && s < 500000;
    }).toList();
    final inactive = customerMetrics.where((e) =>
        (e.value['spending'] as int) == 0).toList();

    double avg(String metric, List<MapEntry<String, Map<String, dynamic>>> list) {
      if (list.isEmpty) return 0;
      int sum = 0;
      for (final e in list) {
        sum += (e.value[metric] as int);
      }
      return sum / list.length;
    }

    int totalTx(List<MapEntry<String, Map<String, dynamic>>> list) {
      int sum = 0;
      for (final e in list) {
        sum += (e.value['txCount'] as int);
      }
      return sum;
    }

    return [
      CustomerSegment(
        name: 'High Value',
        description: 'Top spenders with > Rp 2,000,000 total spending',
        customerCount: highValue.length,
        averageSpending: avg('spending', highValue),
        averagePoints: avg('poin', highValue),
        totalTransactions: totalTx(highValue),
        color: 'gold',
      ),
      CustomerSegment(
        name: 'Regular',
        description: 'Active customers with Rp 500,000 - Rp 2,000,000 spending',
        customerCount: regular.length,
        averageSpending: avg('spending', regular),
        averagePoints: avg('poin', regular),
        totalTransactions: totalTx(regular),
        color: 'blue',
      ),
      CustomerSegment(
        name: 'Occasional',
        description: 'Low spending customers with < Rp 500,000 total',
        customerCount: occasional.length,
        averageSpending: avg('spending', occasional),
        averagePoints: avg('poin', occasional),
        totalTransactions: totalTx(occasional),
        color: 'green',
      ),
      CustomerSegment(
        name: 'Inactive',
        description: 'Registered users with no purchases',
        customerCount: inactive.length,
        averageSpending: 0,
        averagePoints: avg('poin', inactive),
        totalTransactions: 0,
        color: 'grey',
      ),
    ];
  }

  Future<OperationalKPI> getOperationalKPIs() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startOfMonth = DateTime(now.year, now.month, 1);

    final allTx = await _firestore.collection('transactions').get();
    final successfulTx = allTx.docs.where((d) {
      return d.data()['paymentStatus'] == 'paid' ||
          d.data()['paymentStatus'] == 'completed';
    }).length;

    final successRate = allTx.docs.length > 0
        ? (successfulTx * 100 ~/ allTx.docs.length)
        : 100;

    final rewards = await _firestore.collection('rewards').get();
    final lowStock = rewards.docs.where((d) {
      final stock = d.data()['stock'] as int? ?? 0;
      return stock > 0 && stock < 5;
    }).length;

    final todayRedemptions = await _firestore
        .collection('reward_redemptions')
        .where('createdAt', isGreaterThanOrEqualTo: startOfDay)
        .get();

    final prevMonthUsers = await _firestore
        .collection('users')
        .where('createdAt', isLessThan: startOfMonth)
        .get();
    final thisMonthUsers = await _firestore.collection('users').get();
    final growthRate = prevMonthUsers.docs.length > 0
        ? ((thisMonthUsers.docs.length - prevMonthUsers.docs.length) /
                prevMonthUsers.docs.length) *
            100
        : 0.0;

    return OperationalKPI(
      transactionSuccessRate: successRate,
      averageResponseTime: 0,
      membershipGrowthRate: growthRate,
      totalStores: 1,
      totalRewardInventory: rewards.docs.length,
      lowStockRewards: lowStock,
      todayRedemptions: todayRedemptions.docs.length,
      pendingTransactions: allTx.docs
          .where((d) => d.data()['paymentStatus'] == 'pending')
          .length,
    );
  }

  Future<List<DailyRevenuePoint>> getDailyRevenue(int days) async {
    final now = DateTime.now();
    final startDate = DateTime(now.year, now.month, now.day - days + 1);

    final tx = await _firestore
        .collection('transactions')
        .where('createdAt', isGreaterThanOrEqualTo: startDate)
        .get();

    final dailyMap = <String, DailyRevenuePoint>{};
    for (int i = 0; i < days; i++) {
      final date = DateTime(now.year, now.month, now.day - i);
      final key = '${date.year}-${date.month}-${date.day}';
      dailyMap[key] = DailyRevenuePoint(date: date, revenue: 0, orders: 0);
    }

    for (final doc in tx.docs) {
      final t = doc.data()['createdAt'];
      if (t == null) continue;
      final date = (t as Timestamp).toDate();
      final key = '${date.year}-${date.month}-${date.day}';
      if (dailyMap.containsKey(key)) {
        dailyMap[key] = DailyRevenuePoint(
          date: date,
          revenue: dailyMap[key]!.revenue + (doc.data()['grandTotal'] ?? 0) as int,
          orders: dailyMap[key]!.orders + 1,
        );
      }
    }

    final sorted = dailyMap.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return sorted;
  }
}
