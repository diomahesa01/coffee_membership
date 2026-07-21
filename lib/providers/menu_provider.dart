import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/menu_service.dart';

final menuServiceProvider = Provider<MenuService>((ref) {
  return MenuService();
});
