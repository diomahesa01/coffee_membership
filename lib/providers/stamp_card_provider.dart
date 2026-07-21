import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/stamp_card/services/stamp_card_service.dart';
import '../features/stamp_card/models/stamp_card_model.dart';

final stampCardServiceProvider = Provider<StampCardService>((ref) {
  return StampCardService();
});

final stampCardStreamProvider = StreamProvider<StampCardModel?>((ref) {
  return ref.read(stampCardServiceProvider).getStampCard();
});
