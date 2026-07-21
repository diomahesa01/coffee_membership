class AnalyticsSummary {
  final int totalAccounts;
  final int totalMembers;
  final int totalPoints;
  final int totalTransactions;
  final int activePromos;
  final int activeChallenges;
  final int todayTransactions;
  final int todayRevenue;
  final int monthTransactions;
  final int monthRevenue;
  final int totalRevenue;
  final int rewardRedemptions;
  final int newMembersThisMonth;

  AnalyticsSummary({
    required this.totalAccounts,
    required this.totalMembers,
    required this.totalPoints,
    required this.totalTransactions,
    required this.activePromos,
    required this.activeChallenges,
    required this.todayTransactions,
    required this.todayRevenue,
    required this.monthTransactions,
    required this.monthRevenue,
    required this.totalRevenue,
    required this.rewardRedemptions,
    required this.newMembersThisMonth,
  });

  factory AnalyticsSummary.initial() {
    return AnalyticsSummary(
      totalAccounts: 0,
      totalMembers: 0,
      totalPoints: 0,
      totalTransactions: 0,
      activePromos: 0,
      activeChallenges: 0,
      todayTransactions: 0,
      todayRevenue: 0,
      monthTransactions: 0,
      monthRevenue: 0,
      totalRevenue: 0,
      rewardRedemptions: 0,
      newMembersThisMonth: 0,
    );
  }
}

class RevenueReport {
  final int dailyRevenue;
  final int weeklyRevenue;
  final int monthlyRevenue;
  final int previousMonthRevenue;
  final double revenueGrowthPercent;
  final int averageOrderValue;
  final int totalOrders;
  final int dailyOrders;
  final int weeklyOrders;

  RevenueReport({
    required this.dailyRevenue,
    required this.weeklyRevenue,
    required this.monthlyRevenue,
    required this.previousMonthRevenue,
    required this.revenueGrowthPercent,
    required this.averageOrderValue,
    required this.totalOrders,
    required this.dailyOrders,
    required this.weeklyOrders,
  });

  factory RevenueReport.initial() {
    return RevenueReport(
      dailyRevenue: 0,
      weeklyRevenue: 0,
      monthlyRevenue: 0,
      previousMonthRevenue: 0,
      revenueGrowthPercent: 0,
      averageOrderValue: 0,
      totalOrders: 0,
      dailyOrders: 0,
      weeklyOrders: 0,
    );
  }
}

class CampaignAnalytics {
  final String campaignId;
  final String name;
  final String type;
  final int totalRedemptions;
  final int uniqueCustomers;
  final int totalRevenueGenerated;
  final double conversionRate;
  final int daysActive;
  final bool isActive;

  CampaignAnalytics({
    required this.campaignId,
    required this.name,
    required this.type,
    required this.totalRedemptions,
    required this.uniqueCustomers,
    required this.totalRevenueGenerated,
    required this.conversionRate,
    required this.daysActive,
    required this.isActive,
  });
}

class RetentionAnalytics {
  final double repeatPurchaseRate;
  final int totalRepeatCustomers;
  final int totalOneTimeCustomers;
  final int churnedCustomers;
  final double churnRate;
  final double averagePurchaseInterval;
  final int activeMembers;
  final int inactiveMembers;
  final int newCustomersThisMonth;
  final int returningCustomersThisMonth;

  RetentionAnalytics({
    required this.repeatPurchaseRate,
    required this.totalRepeatCustomers,
    required this.totalOneTimeCustomers,
    required this.churnedCustomers,
    required this.churnRate,
    required this.averagePurchaseInterval,
    required this.activeMembers,
    required this.inactiveMembers,
    required this.newCustomersThisMonth,
    required this.returningCustomersThisMonth,
  });

  factory RetentionAnalytics.initial() {
    return RetentionAnalytics(
      repeatPurchaseRate: 0,
      totalRepeatCustomers: 0,
      totalOneTimeCustomers: 0,
      churnedCustomers: 0,
      churnRate: 0,
      averagePurchaseInterval: 0,
      activeMembers: 0,
      inactiveMembers: 0,
      newCustomersThisMonth: 0,
      returningCustomersThisMonth: 0,
    );
  }
}

class CustomerSegment {
  final String name;
  final String description;
  final int customerCount;
  final double averageSpending;
  final double averagePoints;
  final int totalTransactions;
  final String color;

  CustomerSegment({
    required this.name,
    required this.description,
    required this.customerCount,
    required this.averageSpending,
    required this.averagePoints,
    required this.totalTransactions,
    required this.color,
  });
}

class OperationalKPI {
  final int transactionSuccessRate;
  final int averageResponseTime;
  final double membershipGrowthRate;
  final int totalStores;
  final int totalRewardInventory;
  final int lowStockRewards;
  final int todayRedemptions;
  final int pendingTransactions;

  OperationalKPI({
    required this.transactionSuccessRate,
    required this.averageResponseTime,
    required this.membershipGrowthRate,
    required this.totalStores,
    required this.totalRewardInventory,
    required this.lowStockRewards,
    required this.todayRedemptions,
    required this.pendingTransactions,
  });

  factory OperationalKPI.initial() {
    return OperationalKPI(
      transactionSuccessRate: 100,
      averageResponseTime: 0,
      membershipGrowthRate: 0,
      totalStores: 1,
      totalRewardInventory: 0,
      lowStockRewards: 0,
      todayRedemptions: 0,
      pendingTransactions: 0,
    );
  }
}

class DailyRevenuePoint {
  final DateTime date;
  final int revenue;
  final int orders;

  DailyRevenuePoint({required this.date, required this.revenue, required this.orders});
}
