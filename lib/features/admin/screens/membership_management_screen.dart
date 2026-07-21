import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/loyalty/models/loyalty_tier_model.dart';
import '../../../constants/app_colors.dart';

class MembershipManagementScreen extends ConsumerStatefulWidget {
  const MembershipManagementScreen({super.key});

  @override
  ConsumerState<MembershipManagementScreen> createState() => _MembershipManagementScreenState();
}

class _MembershipManagementScreenState extends ConsumerState<MembershipManagementScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Membership')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Konfigurasi Level',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...LoyaltyTierModel.tiers.map((tier) => _buildTierConfigCard(tier)),
          const SizedBox(height: 24),
          const Text(
            'Aturan Membership',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildRuleCard(
            'Konversi Poin',
            'Rp 10.000 = 1 Poin',
            Icons.swap_horiz,
          ),
          _buildRuleCard(
            'Bonus Pendaftaran',
            '100 Poin untuk member baru',
            Icons.card_giftcard,
          ),
          _buildRuleCard(
            'Bonus Referral',
            '50 Poin untuk pengundang + 25 Poin untuk yang mendaftar',
            Icons.people,
          ),
          _buildRuleCard(
            'Bonus Ulang Tahun',
            '100 Poin pada hari ulang tahun',
            Icons.cake,
          ),
        ],
      ),
    );
  }

  Widget _buildTierConfigCard(LoyaltyTierModel tier) {
    final color = Color(int.parse(tier.colorHex));
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.emoji_events, color: color, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tier.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                  const SizedBox(height: 4),
                  Text('Min. Belanja: Rp ${tier.minSpending}', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 4),
                  ...tier.benefits.take(2).map((b) => Text('• $b', style: const TextStyle(fontSize: 11, color: Colors.grey))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleCard(String title, String description, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
      ),
    );
  }
}
