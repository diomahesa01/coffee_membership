import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/analytics_service.dart';
import '../models/analytics_models.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';

class CustomerRetentionScreen extends ConsumerStatefulWidget {
  const CustomerRetentionScreen({super.key});

  @override
  ConsumerState<CustomerRetentionScreen> createState() => _CustomerRetentionScreenState();
}

class _CustomerRetentionScreenState extends ConsumerState<CustomerRetentionScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();
  RetentionAnalytics? _retention;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final retention = await _analyticsService.getRetentionAnalytics();
      setState(() {
        _retention = retention;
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
        title: const Text('Customer Retention'),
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
                  _buildSectionTitle('Retention Metrics'),
                  const SizedBox(height: AppSizes.sm),
                  _buildRetentionGrid(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Customer Distribution'),
                  const SizedBox(height: AppSizes.sm),
                  _buildDistributionCard(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Activity Summary'),
                  const SizedBox(height: AppSizes.sm),
                  _buildActivityCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    if (_retention == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B3A2D), Color(0xFF2C5E49)],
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
              const Icon(Icons.favorite, color: AppColors.goldLight, size: 24),
              const SizedBox(width: 12),
              Text(
                'Retention Overview',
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
              _headerStat('Repeat Rate', '${_retention!.repeatPurchaseRate.toStringAsFixed(1)}%'),
              _headerStat('Churn Rate', '${_retention!.churnRate.toStringAsFixed(1)}%'),
              _headerStat('Avg Interval', '${_retention!.averagePurchaseInterval.toStringAsFixed(0)} days'),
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

  Widget _buildRetentionGrid() {
    if (_retention == null) return const SizedBox.shrink();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _metricCard(
                'Repeat Customers',
                '${_retention!.totalRepeatCustomers}',
                Icons.repeat,
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricCard(
                'One-Time Customers',
                '${_retention!.totalOneTimeCustomers}',
                Icons.person_outline,
                Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _metricCard(
                'Churned (3mo)',
                '${_retention!.churnedCustomers}',
                Icons.person_off,
                Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricCard(
                'Active Members',
                '${_retention!.activeMembers}',
                Icons.people,
                AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metricCard(String label, String value, IconData icon, Color color) {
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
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

  Widget _buildDistributionCard() {
    if (_retention == null) return const SizedBox.shrink();
    final total = _retention!.totalRepeatCustomers + _retention!.totalOneTimeCustomers;
    final repeatPercent = total > 0 ? (_retention!.totalRepeatCustomers / total) * 100 : 0.0;
    final oneTimePercent = total > 0 ? (_retention!.totalOneTimeCustomers / total) * 100 : 0.0;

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
            'Repeat vs One-Time',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSizes.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 24,
              child: Row(
                children: [
                  Flexible(
                    flex: repeatPercent.toInt(),
                    child: Container(color: Colors.green),
                  ),
                  Flexible(
                    flex: oneTimePercent.toInt(),
                    child: Container(color: Colors.blue.shade200),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Row(
                children: [
                  Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text('Repeat (${repeatPercent.toStringAsFixed(0)}%)', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                ],
              ),
              Row(
                children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: Colors.blue.shade200, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text('One-Time (${oneTimePercent.toStringAsFixed(0)}%)', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard() {
    if (_retention == null) return const SizedBox.shrink();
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
              Expanded(
                child: _activityItem(
                  'New This Month',
                  '${_retention!.newCustomersThisMonth}',
                  Icons.person_add,
                  Colors.teal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _activityItem(
                  'Returning This Month',
                  '${_retention!.returningCustomersThisMonth}',
                  Icons.person,
                  AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            children: [
              Expanded(
                child: _activityItem(
                  'Active Members',
                  '${_retention!.activeMembers}',
                  Icons.people_alt,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _activityItem(
                  'Inactive Members',
                  '${_retention!.inactiveMembers}',
                  Icons.people_outline,
                  Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _activityItem(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink)),
            Text(label, style: TextStyle(color: AppColors.muted, fontSize: 10)),
          ],
        ),
      ],
    );
  }
}
