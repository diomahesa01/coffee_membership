import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/kasir_service.dart';

final kasirServiceProvider = Provider<KasirService>((ref) {
  return KasirService();
});
