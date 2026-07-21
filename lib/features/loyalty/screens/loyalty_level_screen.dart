import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/user_model.dart';
import '../models/loyalty_tier_model.dart';
import '../../../providers/user_provider.dart';

class LoyaltyLevelScreen extends ConsumerWidget {
  const LoyaltyLevelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Level Membership')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) {
          if (user == null) return const Center(child: Text('Silakan login'));
          return _buildContent(user);
        },
      ),
    );
  }

  Widget _buildContent(UserModel user) {
    final totalSpending = user.totalTransaksi;
    final currentTierName = user.level;
    final currentTier = LoyaltyTierModel.getTier(totalSpending);
    final nextTierName = LoyaltyTierModel.getNextTierName(totalSpending);
    final nextThreshold = LoyaltyTierModel.getNextTierThreshold(totalSpending);
    final progress = LoyaltyTierModel.getProgress(totalSpending);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildCurrentTierCard(currentTier, currentTierName, totalSpending, progress, nextThreshold, nextTierName),
        const SizedBox(height: 24),
        const Text('Semua Level', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...LoyaltyTierModel.tiers.map((tier) => _buildTierCard(tier, currentTierName)),
      ],
    );
  }

  Widget _buildCurrentTierCard(LoyaltyTierModel tier, String currentTierName, int totalSpending, double progress, int nextThreshold, String nextTierName) {
    final color = Color(int.parse(tier.colorHex));
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color, color.withOpacity(0.8)]),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Icon(Icons.emoji_events, color: Colors.white, size: 48),
            const SizedBox(height: 8),
            Text(currentTierName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(tier.description, style: const TextStyle(color: Colors.white70, fontSize: 12), textAlign: TextAlign.center),
            if (currentTierName != 'Platinum') ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Rp $totalSpending / Rp $nextThreshold ke $nextTierName',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTierCard(LoyaltyTierModel tier, String currentTierName) {
    final color = Color(int.parse(tier.colorHex));
    final isCurrent = tier.name == currentTierName;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isCurrent ? BorderSide(color: color, width: 2) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events, color: color, size: 28),
                const SizedBox(width: 8),
                Text(tier.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                if (isCurrent) ...[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                    child: const Text('Aktif', style: TextStyle(color: Colors.white, fontSize: 10)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(tier.description, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 8),
            ...tier.benefits.map((b) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(Icons.check_circle, size: 14, color: Colors.green),
                  const SizedBox(width: 8),
                  Text(b, style: const TextStyle(fontSize: 12)),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}
