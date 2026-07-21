import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/analytics_service.dart';
import '../models/analytics_models.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';

class CustomerSegmentationScreen extends ConsumerStatefulWidget {
  const CustomerSegmentationScreen({super.key});

  @override
  ConsumerState<CustomerSegmentationScreen> createState() => _CustomerSegmentationScreenState();
}

class _CustomerSegmentationScreenState extends ConsumerState<CustomerSegmentationScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();
  List<CustomerSegment> _segments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final segments = await _analyticsService.getCustomerSegments();
      setState(() {
        _segments = segments;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Color _segmentColor(String color) {
    switch (color) {
      case 'gold':
        return const Color(0xFF9A6E32);
      case 'blue':
        return const Color(0xFF2E6B9E);
      case 'green':
        return Colors.green;
      case 'grey':
        return Colors.grey;
      default:
        return AppColors.primary;
    }
  }

  IconData _segmentIcon(String color) {
    switch (color) {
      case 'gold':
        return Icons.workspace_premium;
      case 'blue':
        return Icons.people;
      case 'green':
        return Icons.person;
      default:
        return Icons.person_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Customer Segmentation'),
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
                  _buildSectionTitle('Segments Overview'),
                  const SizedBox(height: AppSizes.sm),
                  _buildSegmentsDistribution(),
                  const SizedBox(height: AppSizes.lg),
                  _buildSectionTitle('Segment Details'),
                  const SizedBox(height: AppSizes.sm),
                  ..._segments.map((s) => _buildSegmentCard(s)),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    final totalCustomers = _segments.fold<int>(0, (s, seg) => s + seg.customerCount);
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo.shade800, Colors.indigo.shade600],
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
              const Icon(Icons.segment, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Text(
                'Segmentation Overview',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            '$totalCustomers customers across ${_segments.length} segments',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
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

  Widget _buildSegmentsDistribution() {
    final total = _segments.fold<int>(0, (s, seg) => s + seg.customerCount);
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: _segments.map((seg) {
          final percent = total > 0 ? (seg.customerCount / total) * 100 : 0.0;
          final color = _segmentColor(seg.color);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(_segmentIcon(seg.color), color: color, size: 16),
                        const SizedBox(width: 6),
                        Text(seg.name, style: const TextStyle(color: AppColors.ink, fontSize: 13)),
                      ],
                    ),
                    Text(
                      '${seg.customerCount} (${percent.toStringAsFixed(1)}%)',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: total > 0 ? seg.customerCount / total : 0,
                    backgroundColor: color.withValues(alpha: 0.1),
                    color: color,
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSegmentCard(CustomerSegment segment) {
    final color = _segmentColor(segment.color);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Icon(_segmentIcon(segment.color), color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      segment.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      segment.description,
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${segment.customerCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          const Divider(height: 1),
          const SizedBox(height: AppSizes.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _segmentDetail('Avg Spending', _formatRupiah(segment.averageSpending)),
              _segmentDetail('Avg Points', '${segment.averagePoints}'),
              _segmentDetail('Transactions', '${segment.totalTransactions}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _segmentDetail(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink, fontSize: 13)),
        Text(label, style: TextStyle(color: AppColors.muted, fontSize: 10)),
      ],
    );
  }

  String _formatRupiah(double amount) {
    final formatted = amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }
}
