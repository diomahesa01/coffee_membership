import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/wallet_model.dart';
import '../../../utils/formatters.dart';

class TransactionItem extends ConsumerWidget {
  final WalletTransaction transaction;

  const TransactionItem({super.key, required this.transaction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCredit = transaction.type == 'top_up' || transaction.type == 'bonus';
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isCredit ? Colors.green.shade50 : Colors.red.shade50,
        child: Icon(isCredit ? Icons.arrow_downward : Icons.arrow_upward, color: isCredit ? Colors.green : Colors.red),
      ),
      title: Text(transaction.description),
      subtitle: Text(Formatters.dateTime(transaction.createdAt)),
      trailing: Text(
        '${isCredit ? '+' : '-'}Rp ${transaction.amount}',
        style: TextStyle(color: isCredit ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
      ),
    );
  }
}
