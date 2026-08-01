import 'dart:math' as math;
import 'transaction_model.dart';

class MenuSalesData {
  final String nama;
  final String? kategori;
  final int quantity;
  final int revenue;
  final int transactionCount;

  const MenuSalesData({
    required this.nama,
    this.kategori,
    required this.quantity,
    required this.revenue,
    required this.transactionCount,
  });
}

class CategorySalesData {
  final String nama;
  final int quantity;
  final int revenue;

  const CategorySalesData({
    required this.nama,
    required this.quantity,
    required this.revenue,
  });
}

class PaymentSalesData {
  final String method;
  final int count;
  final int revenue;

  const PaymentSalesData({
    required this.method,
    required this.count,
    required this.revenue,
  });
}

class DailySalesData {
  final DateTime date;
  final int revenue;
  final int transactions;

  const DailySalesData({
    required this.date,
    required this.revenue,
    required this.transactions,
  });
}

class RecapData {
  final int totalRevenue;
  final int totalTransactions;
  final int totalItems;
  final int totalDiscount;
  final int totalRefund;
  final int refundCount;
  final int fullRefundCount;
  final List<MenuSalesData> menuSales;
  final List<CategorySalesData> categories;
  final List<PaymentSalesData> payments;
  final List<int> hourlyRevenue;
  final List<int> hourlyTransactions;
  final List<DailySalesData> dailySales;

  const RecapData({
    required this.totalRevenue,
    required this.totalTransactions,
    required this.totalItems,
    required this.totalDiscount,
    required this.totalRefund,
    required this.refundCount,
    required this.fullRefundCount,
    required this.menuSales,
    required this.categories,
    required this.payments,
    required this.hourlyRevenue,
    required this.hourlyTransactions,
    required this.dailySales,
  });

  int get avgTransactionValue =>
      totalTransactions == 0 ? 0 : (totalRevenue / totalTransactions).round();

  int? get peakHour {
    if (hourlyTransactions.every((v) => v == 0)) return null;
    var best = 0;
    for (var i = 1; i < hourlyTransactions.length; i++) {
      if (hourlyTransactions[i] > hourlyTransactions[best]) best = i;
    }
    return best;
  }

  DailySalesData? get peakDay {
    if (dailySales.isEmpty) return null;
    return dailySales.reduce((a, b) => b.revenue > a.revenue ? b : a);
  }
}

class RecapAggregator {
  static RecapData aggregate(List<CashierTransaction> transactions) {
    final menuMap = <String, _MenuAccumulator>{};
    final categoryMap = <String, _CategoryAccumulator>{};
    final paymentMap = <String, _PaymentAccumulator>{};
    final dailyMap = <String, _DailyAccumulator>{};
    final hourlyRevenue = List<int>.filled(24, 0);
    final hourlyTransactions = List<int>.filled(24, 0);

    int totalRevenue = 0;
    int totalTransactions = 0;
    int totalItems = 0;
    int totalDiscount = 0;
    int totalRefund = 0;
    int refundCount = 0;
    int fullRefundCount = 0;

    for (final tx in transactions) {
      final isCounted =
          tx.status == 'completed' || tx.status == 'partially_refunded';

      if (tx.totalRefunded > 0) {
        totalRefund += tx.totalRefunded;
        refundCount++;
        if (tx.status == 'refunded') fullRefundCount++;
      }

      if (!isCounted) continue;

      final netAmount = math.max(0, tx.grandTotal - tx.totalRefunded);
      totalTransactions++;
      totalRevenue += netAmount;
      totalDiscount += tx.discount ?? 0;

      for (final item in tx.items) {
        final remainingQty = item.remainingQuantity;
        if (remainingQty <= 0) continue;
        totalItems += remainingQty;
        final revenue = item.harga * remainingQty;

        final menu = menuMap.putIfAbsent(
          item.nama,
          () => _MenuAccumulator(nama: item.nama, kategori: item.kategori),
        );
        menu.quantity += remainingQty;
        menu.revenue += revenue;
        menu.transactionCount += 1;

        final kategori =
            (item.kategori?.isNotEmpty ?? false) ? item.kategori! : 'Lainnya';
        final category = categoryMap.putIfAbsent(
          kategori,
          () => _CategoryAccumulator(nama: kategori),
        );
        category.quantity += remainingQty;
        category.revenue += revenue;
      }

      final payment = paymentMap.putIfAbsent(
        tx.paymentMethod,
        () => _PaymentAccumulator(method: tx.paymentMethod),
      );
      payment.count += 1;
      payment.revenue += netAmount;

      final hour = tx.createdAt.hour;
      hourlyRevenue[hour] += netAmount;
      hourlyTransactions[hour] += 1;

      final dayKey = '${tx.createdAt.year}-${tx.createdAt.month}-${tx.createdAt.day}';
      final day = dailyMap.putIfAbsent(
        dayKey,
        () => _DailyAccumulator(
          date: DateTime(tx.createdAt.year, tx.createdAt.month, tx.createdAt.day),
        ),
      );
      day.revenue += netAmount;
      day.transactions += 1;
    }

    final menuSales = menuMap.values
        .map((m) => MenuSalesData(
              nama: m.nama,
              kategori: m.kategori,
              quantity: m.quantity,
              revenue: m.revenue,
              transactionCount: m.transactionCount,
            ))
        .toList()
      ..sort((a, b) => b.quantity.compareTo(a.quantity));

    final categories = categoryMap.values
        .map((c) => CategorySalesData(
              nama: c.nama,
              quantity: c.quantity,
              revenue: c.revenue,
            ))
        .toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    final payments = paymentMap.values
        .map((p) => PaymentSalesData(
              method: p.method,
              count: p.count,
              revenue: p.revenue,
            ))
        .toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    final dailySales = dailyMap.values
        .map((d) => DailySalesData(
              date: d.date,
              revenue: d.revenue,
              transactions: d.transactions,
            ))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return RecapData(
      totalRevenue: totalRevenue,
      totalTransactions: totalTransactions,
      totalItems: totalItems,
      totalDiscount: totalDiscount,
      totalRefund: totalRefund,
      refundCount: refundCount,
      fullRefundCount: fullRefundCount,
      menuSales: menuSales,
      categories: categories,
      payments: payments,
      hourlyRevenue: hourlyRevenue,
      hourlyTransactions: hourlyTransactions,
      dailySales: dailySales,
    );
  }
}

class _MenuAccumulator {
  final String nama;
  final String? kategori;
  int quantity = 0;
  int revenue = 0;
  int transactionCount = 0;

  _MenuAccumulator({required this.nama, this.kategori});
}

class _CategoryAccumulator {
  final String nama;
  int quantity = 0;
  int revenue = 0;

  _CategoryAccumulator({required this.nama});
}

class _PaymentAccumulator {
  final String method;
  int count = 0;
  int revenue = 0;

  _PaymentAccumulator({required this.method});
}

class _DailyAccumulator {
  final DateTime date;
  int revenue = 0;
  int transactions = 0;

  _DailyAccumulator({required this.date});
}
