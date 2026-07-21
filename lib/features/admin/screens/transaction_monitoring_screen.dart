import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../providers/admin_provider.dart';
import '../../../utils/formatters.dart';

class TransactionMonitoringScreen extends ConsumerStatefulWidget {
  const TransactionMonitoringScreen({super.key});

  @override
  ConsumerState<TransactionMonitoringScreen> createState() => _TransactionMonitoringScreenState();
}

class _TransactionMonitoringScreenState extends ConsumerState<TransactionMonitoringScreen> {
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await ref.read(adminManagementServiceProvider).getTransactionStats();
    if (mounted) setState(() => _stats = stats);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Monitoring Transaksi')),
      body: Column(
        children: [
          if (_stats != null) _buildStatsCards(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(alignment: Alignment.centerLeft, child: Text('Riwayat Transaksi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          ),
          Expanded(child: _buildTransactionList()),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: _statCard('Hari Ini', '${_stats!['todayTransactions']}', 'Rp ${_stats!['todayRevenue']}', Icons.today)),
          const SizedBox(width: 8),
          Expanded(child: _statCard('Bulan Ini', '${_stats!['monthTransactions']}', 'Rp ${_stats!['monthRevenue']}', Icons.date_range)),
        ],
      ),
    );
  }

  Widget _statCard(String title, String count, String revenue, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: const Color(0xFF6F4E37)),
                const SizedBox(width: 4),
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(revenue, style: const TextStyle(fontSize: 11, color: Colors.green)),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList() {
    return StreamBuilder<QuerySnapshot>(
      stream: ref.read(adminManagementServiceProvider).getAllTransactions(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final transactions = snapshot.data!.docs;
        if (transactions.isEmpty) return const Center(child: Text('Belum ada transaksi'));

        return ListView.builder(
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final doc = transactions[index];
            final data = doc.data() as Map<String, dynamic>;
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: data['paymentStatus'] == 'paid' ? Colors.green.shade50 : Colors.orange.shade50,
                child: Icon(
                  data['paymentStatus'] == 'paid' ? Icons.check_circle : Icons.pending,
                  color: data['paymentStatus'] == 'paid' ? Colors.green : Colors.orange,
                ),
              ),
              title: Text('Order #${data['orderNumber'] ?? '-'}'),
              subtitle: Text('${data['userId']?.toString().substring(0, 8) ?? '-'} | ${Formatters.dateTime(data['createdAt']?.toDate())}'),
              trailing: Text(Formatters.currency(data['grandTotal'] ?? 0), style: const TextStyle(fontWeight: FontWeight.bold)),
            );
          },
        );
      },
    );
  }
}
