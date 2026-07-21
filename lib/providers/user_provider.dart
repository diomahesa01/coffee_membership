import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';
import '../models/transaksi_model.dart'; // Ditambahkan untuk mendukung tipe data TransaksiModel
import 'auth_provider.dart';

final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

final currentUserStreamProvider = StreamProvider<UserModel?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid.isEmpty) return Stream.value(null);
  return ref.read(userServiceProvider).getUserStream(uid);
});

// ─── PROVIDER BARU: RIWAYAT PESANAN ──────────────────────────────────────────
// Provider ini otomatis mendengarkan data transaksi pesanan menu milik user aktif
final riwayatPesananStreamProvider = StreamProvider<List<TransaksiModel>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid.isEmpty) return Stream.value([]);
  final userService = ref.watch(userServiceProvider);
  return userService.getRiwayatPesananMenu(uid);
});