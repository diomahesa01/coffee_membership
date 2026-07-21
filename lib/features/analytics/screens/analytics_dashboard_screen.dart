import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/analytics_service.dart';
import '../models/analytics_models.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';

class AnalyticsDashboardScreen extends ConsumerStatefulWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  ConsumerState<AnalyticsDashboardScreen> createState() => _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends ConsumerState<AnalyticsDashboardScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();
  AnalyticsSummary? _summary;
  RevenueReport? _revenue;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final summary = await _analyticsService.getSummary();
      final revenue = await _analyticsService.getRevenueReport();
      setState(() {
        _summary = summary;
        _revenue = revenue;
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
        title: const Text('Business Intelligence'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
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
                  _buildSectionTitle('Key Metrics'),
                  const SizedBox(height: AppSizes.sm),
                  _buildKeyMetricsGrid(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Revenue Overview'),
                  const SizedBox(height: AppSizes.sm),
                  _buildRevenueCard(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Member Activity'),
                  const SizedBox(height: AppSizes.sm),
                  _buildMemberActivityGrid(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Campaign Performance'),
                  const SizedBox(height: AppSizes.sm),
                  _buildCampaignSummary(),
                  const SizedBox(height: AppSizes.xl),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF2C5E49)],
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
              const Icon(Icons.analytics_rounded, color: AppColors.goldLight, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Analytics Dashboard',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      'Data-driven insights for your business',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          if (_revenue != null)
            Row(
              children: [
                _buildHeaderStat(
                  'Today',
                  _formatRupiah(_revenue!.dailyRevenue),
                  Icons.today,
                ),
                const SizedBox(width: 16),
                _buildHeaderStat(
                  'This Month',
                  _formatRupiah(_revenue!.monthlyRevenue),
                  Icons.date_range,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.goldLight, size: 16),
                const SizedBox(width: 6),
                Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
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

  Widget _buildKeyMetricsGrid() {
    if (_summary == null) return const SizedBox.shrink();
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _metricCard('Total Accounts', '${_summary!.totalAccounts}', Icons.person, const Color(0xFF2E6B9E))),
            const SizedBox(width: 12),
            Expanded(child: _metricCard('Total Members', '${_summary!.totalMembers}', Icons.workspace_premium, AppColors.primary)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _metricCard('Total Points', '${_summary!.totalPoints}', Icons.stars, const Color(0xFF9A6E32))),
            const SizedBox(width: 12),
            Expanded(child: _metricCard('Transactions', '${_summary!.totalTransactions}', Icons.receipt_long, Colors.green.shade700)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _metricCard('Active Promos', '${_summary!.activePromos}', Icons.campaign, Colors.orange.shade800)),
            const SizedBox(width: 12),
            Expanded(child: _metricCard('Active Challenges', '${_summary!.activeChallenges}', Icons.outlined_flag, Colors.purple.shade700)),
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
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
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
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueCard() {
    if (_revenue == null) return const SizedBox.shrink();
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildRevenueItem('Daily', _formatRupiah(_revenue!.dailyRevenue), '${_revenue!.dailyOrders} orders'),
              Container(width: 1, height: 40, color: Colors.grey.shade200),
              _buildRevenueItem('Weekly', _formatRupiah(_revenue!.weeklyRevenue), '${_revenue!.weeklyOrders} orders'),
              Container(width: 1, height: 40, color: Colors.grey.shade200),
              _buildRevenueItem('Monthly', _formatRupiah(_revenue!.monthlyRevenue), '${_revenue!.revenueGrowthPercent.toStringAsFixed(1)}% growth'),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          const Divider(),
          const SizedBox(height: AppSizes.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoChip('Avg Order', _formatRupiah(_revenue!.averageOrderValue)),
              _buildInfoChip('Total Orders', '${_revenue!.totalOrders}'),
              _buildInfoChip('Prev Month', _formatRupiah(_revenue!.previousMonthRevenue)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueItem(String label, String value, String subtitle) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: AppColors.muted, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.ink),
        ),
        Text(subtitle, style: TextStyle(color: AppColors.muted, fontSize: 10)),
      ],
    );
  }

  Widget _buildInfoChip(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.ink)),
        Text(label, style: TextStyle(color: AppColors.muted, fontSize: 11)),
      ],
    );
  }

  Widget _buildMemberActivityGrid() {
    if (_summary == null) return const SizedBox.shrink();
    return Row(
      children: [
        Expanded(
          child: _metricCard(
            'New Members (Month)',
            '${_summary!.newMembersThisMonth}',
            Icons.person_add,
            Colors.teal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _metricCard(
            'Redemptions (Month)',
            '${_summary!.rewardRedemptions}',
            Icons.card_giftcard,
            Colors.deepOrange,
          ),
        ),
      ],
    );
  }

  Widget _buildCampaignSummary() {
    if (_summary == null) return const SizedBox.shrink();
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
          Row(
            children: [
              const Icon(Icons.campaign, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Campaign Summary',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            children: [
              _buildSummaryItem('Active Promos', '${_summary!.activePromos}', Icons.discount),
              const SizedBox(width: 16),
              _buildSummaryItem('Active Challenges', '${_summary!.activeChallenges}', Icons.flag),
              const SizedBox(width: 16),
              _buildSummaryItem('Today Revenue', _formatRupiah(_summary!.todayRevenue), Icons.trending_up),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          Text(label, style: TextStyle(color: AppColors.muted, fontSize: 10)),
        ],
      ),
    );
  }

  String _formatRupiah(int amount) {
    final formatted = amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }
}
