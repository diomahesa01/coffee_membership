import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/analytics_service.dart';
import '../models/analytics_models.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';

class OperationalKPIsScreen extends ConsumerStatefulWidget {
  const OperationalKPIsScreen({super.key});

  @override
  ConsumerState<OperationalKPIsScreen> createState() => _OperationalKPIsScreenState();
}

class _OperationalKPIsScreenState extends ConsumerState<OperationalKPIsScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();
  OperationalKPI? _kpi;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final kpi = await _analyticsService.getOperationalKPIs();
      setState(() {
        _kpi = kpi;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Operational KPIs'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.md),
                children: [
                  _buildHeader(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Performance Metrics'),
                  const SizedBox(height: AppSizes.sm),
                  _buildPerformanceGrid(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Reward Inventory'),
                  const SizedBox(height: AppSizes.sm),
                  _buildInventoryCard(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Growth Metrics'),
                  const SizedBox(height: AppSizes.sm),
                  _buildGrowthCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    if (_kpi == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade800, Colors.teal.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.speed, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Text(
                'Operational Overview',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _headerStat('Success Rate', '${_kpi!.transactionSuccessRate}%'),
              _headerStat('Membership Growth', '${_kpi!.membershipGrowthRate.toStringAsFixed(1)}%'),
              _headerStat('Stores', '${_kpi!.totalStores}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.ink,
          ),
    );
  }

  Widget _buildPerformanceGrid() {
    if (_kpi == null) return const SizedBox.shrink();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _kpiCard(
                'Transaction Success',
                '${_kpi!.transactionSuccessRate}%',
                Icons.check_circle,
                _kpi!.transactionSuccessRate >= 95 ? Colors.green : Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _kpiCard(
                'Today Redemptions',
                '${_kpi!.todayRedemptions}',
                Icons.redeem,
                Colors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _kpiCard(
                'Pending Transactions',
                '${_kpi!.pendingTransactions}',
                Icons.pending,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _kpiCard(
                'Response Time',
                '${_kpi!.averageResponseTime}ms',
                Icons.timer,
                Colors.blue,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              if (label == 'Transaction Success')
                Icon(
                  _kpi!.transactionSuccessRate >= 95 ? Icons.thumb_up : Icons.warning,
                  color: _kpi!.transactionSuccessRate >= 95 ? Colors.green : Colors.orange,
                  size: 16,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
          ),
          Text(label, style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildInventoryCard() {
    if (_kpi == null) return const SizedBox.shrink();
    final inStock = _kpi!.totalRewardInventory - _kpi!.lowStockRewards;
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _inventoryItem('Total Rewards', '${_kpi!.totalRewardInventory}', Icons.inventory, Colors.blue),
              const SizedBox(width: 16),
              _inventoryItem('In Stock', '$inStock', Icons.check_circle, Colors.green),
              const SizedBox(width: 16),
              _inventoryItem('Low Stock', '${_kpi!.lowStockRewards}', Icons.warning, _kpi!.lowStockRewards > 0 ? Colors.red : Colors.grey),
            ],
          ),
        ],
      ),
    );
  }

  Widget _inventoryItem(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink, fontSize: 16)),
          Text(label, style: TextStyle(color: AppColors.muted, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildGrowthCard() {
    if (_kpi == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Membership Growth',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            children: [
              _growthIndicator('Growth Rate', '${_kpi!.membershipGrowthRate.toStringAsFixed(1)}%', _kpi!.membershipGrowthRate >= 0 ? Colors.green : Colors.red),
              const SizedBox(width: 24),
              _growthIndicator('Total Stores', '${_kpi!.totalStores}', Colors.blue),
              const SizedBox(width: 24),
              _growthIndicator('Active Rewards', '${_kpi!.totalRewardInventory}', AppColors.primary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _growthIndicator(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink, fontSize: 16)),
        Text(label, style: TextStyle(color: AppColors.muted, fontSize: 11)),
      ],
    );
  }
}
