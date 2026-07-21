import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/wallet/services/wallet_service.dart';
import '../features/wallet/models/wallet_model.dart';

final walletServiceProvider = Provider<WalletService>((ref) {
  return WalletService();
});

final walletStreamProvider = StreamProvider<WalletModel>((ref) {
  return ref.read(walletServiceProvider).getWalletStream();
});

final walletTransactionsProvider = StreamProvider<List<WalletTransaction>>((ref) {
  return ref.read(walletServiceProvider).getTransactionHistory();
});
