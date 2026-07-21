import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/coffee_passport/services/passport_service.dart';
import '../features/coffee_passport/models/passport_model.dart';

final passportServiceProvider = Provider<PassportService>((ref) {
  return PassportService();
});

final outletsStreamProvider = StreamProvider<List<OutletModel>>((ref) {
  return ref.read(passportServiceProvider).getAllOutlets();
});

final passportVisitsProvider = StreamProvider<List<PassportVisitModel>>((ref) {
  return ref.read(passportServiceProvider).getMyVisits();
});
