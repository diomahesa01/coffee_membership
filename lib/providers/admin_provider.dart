import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/admin_service.dart';
import '../features/admin/services/admin_management_service.dart';
import '../models/user_model.dart';

final adminServiceProvider = Provider<AdminService>((ref) {
  return AdminService();
});

final adminManagementServiceProvider = Provider<AdminManagementService>((ref) {
  return AdminManagementService();
});

final allUsersProvider = StreamProvider<QuerySnapshot>((ref) {
  return ref.read(adminServiceProvider).getAllUsers();
});
