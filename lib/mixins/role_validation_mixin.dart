import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/auth_provider.dart';
import '../routes/route_names.dart';

mixin RoleValidationMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _roleValidated = false;

  bool get isRoleValidated => _roleValidated;

  Future<void> validateRole(String allowedRole) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, RouteNames.login);
      }
      return;
    }

    final role = await ref.read(authServiceProvider).dapatkanRoleUser(uid);
    if (!mounted) return;

    if (role != allowedRole) {
      _redirectByRole(role);
    } else {
      _roleValidated = true;
      if (mounted) setState(() {});
    }
  }

  void _redirectByRole(String role) {
    switch (role) {
      case 'admin':
        Navigator.pushReplacementNamed(context, RouteNames.admin);
        break;
      case 'kasir':
        Navigator.pushReplacementNamed(context, RouteNames.kasir);
        break;
      default:
        Navigator.pushReplacementNamed(context, RouteNames.home);
    }
  }
}
