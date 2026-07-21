import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/analytics_service.dart';
import '../models/analytics_models.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';

class CampaignAnalyticsScreen extends ConsumerStatefulWidget {
  const CampaignAnalyticsScreen({super.key});

  @override
  ConsumerState<CampaignAnalyticsScreen> createState() => _CampaignAnalyticsScreenState();
}

class _CampaignAnalyticsScreenState extends ConsumerState<CampaignAnalyticsScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();
  List<CampaignAnalytics> _campaigns = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final campaigns = await _analyticsService.getCampaignAnalytics();
      setState(() {
        _campaigns = campaigns;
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
        title: const Text('Campaign Analytics'),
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
              child: _campaigns.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.campaign, size: 64, color: AppColors.muted),
                          const SizedBox(height: 16),
                          Text('No campaigns yet', style: TextStyle(color: AppColors.muted)),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(AppSizes.md),
                      children: [
                        _buildSummaryBar(),
                        const SizedBox(height: AppSizes.lg),
                        _buildSectionTitle('Campaign Performance'),
                        const SizedBox(height: AppSizes.sm),
                        ..._campaigns.map((c) => _buildCampaignCard(c)),
                      ],
                    ),
            ),
    );
  }

  Widget _buildSummaryBar() {
    final active = _campaigns.where((c) => c.isActive).length;
    final totalRedemptions = _campaigns.fold<int>(0, (s, c) => s + c.totalRedemptions);
    final totalRevenue = _campaigns.fold<int>(0, (s, c) => s + c.totalRevenueGenerated);

    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade800, Colors.deepOrange.shade600],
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
              const Icon(Icons.campaign, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Text(
                'Campaign Overview',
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
              _buildSummaryStat('Active', '$active', Icons.check_circle),
              _buildSummaryStat('Redemptions', '$totalRedemptions', Icons.redeem),
              _buildSummaryStat('Revenue', _formatRupiah(totalRevenue), Icons.monetization_on),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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

  Widget _buildCampaignCard(CampaignAnalytics campaign) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppSizes.md),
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: campaign.isActive ? Colors.green.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Text(
                  campaign.isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    fontSize: 11,
                    color: campaign.isActive ? Colors.green : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  campaign.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink),
                ),
              ),
              Text(campaign.type, style: TextStyle(color: AppColors.muted, fontSize: 12)),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _campaignStat('Redemptions', '${campaign.totalRedemptions}'),
              _campaignStat('Customers', '${campaign.uniqueCustomers}'),
              _campaignStat('Conversion', '${campaign.conversionRate.toStringAsFixed(1)}%'),
              _campaignStat('Revenue', _formatRupiah(campaign.totalRevenueGenerated)),
            ],
          ),
          if (campaign.daysActive > 0) ...[
            const SizedBox(height: 8),
            Text(
              '${campaign.daysActive} days active',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  Widget _campaignStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink, fontSize: 14)),
        Text(label, style: TextStyle(color: AppColors.muted, fontSize: 10)),
      ],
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
