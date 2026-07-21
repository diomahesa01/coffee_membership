import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final currentUserProvider = Provider<User?>((ref) {
  return FirebaseAuth.instance.currentUser;
});

final currentUidProvider = Provider<String>((ref) {
  return FirebaseAuth.instance.currentUser?.uid ?? '';
});

final userRoleProvider = FutureProvider<String>((ref) async {
  final uid = ref.watch(currentUidProvider);
  if (uid.isEmpty) return 'guest';
  final service = ref.watch(authServiceProvider);
  return service.dapatkanRoleUser(uid);
});
