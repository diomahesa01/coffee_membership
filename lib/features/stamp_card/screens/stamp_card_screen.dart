import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/stamp_card_service.dart';
import '../models/stamp_card_model.dart';
import '../../../providers/stamp_card_provider.dart';

class StampCardScreen extends ConsumerStatefulWidget {
  const StampCardScreen({super.key});

  @override
  ConsumerState<StampCardScreen> createState() => _StampCardScreenState();
}

class _StampCardScreenState extends ConsumerState<StampCardScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(stampCardServiceProvider).initializeIfNotExists();
  }

  @override
  Widget build(BuildContext context) {
    final stampAsync = ref.watch(stampCardStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kartu Stamp')),
      body: stampAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (stampCard) {
          if (stampCard == null) {
            return const Center(child: Text('Kartu stamp belum tersedia'));
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildStampCard(stampCard),
                const SizedBox(height: 24),
                if (stampCard.isFull)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _claimReward,
                      icon: const Icon(Icons.card_giftcard),
                      label: const Text('Klaim Reward Gratis!'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                Text(
                  'Total stamp terkumpul: ${stampCard.totalStamps}',
                  style: const TextStyle(color: Colors.grey),
                ),
                Text(
                  'Reward sudah diklaim: ${stampCard.freeRewardClaimed}x',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStampCard(StampCardModel stampCard) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6F4E37), Color(0xFF4A3520)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Text('Kartu Stamp', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(stampCard.maxStamps, (index) {
                final isFilled = index < stampCard.currentStamps;
                return Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isFilled ? Colors.amber : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withOpacity(0.5)),
                  ),
                  child: isFilled
                      ? const Icon(Icons.coffee, color: Colors.brown, size: 24)
                      : const Icon(Icons.coffee_outlined, color: Colors.white38, size: 24),
                );
              }),
            ),
            const SizedBox(height: 16),
            Text(
              '${stampCard.currentStamps} / ${stampCard.maxStamps}',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: stampCard.progress,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _claimReward() async {
    try {
      await ref.read(stampCardServiceProvider).claimFreeReward();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reward berhasil diklaim! Silakan tunjukkan ke kasir.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }
}
