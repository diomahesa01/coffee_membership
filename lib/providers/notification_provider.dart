import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/notification_service.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final unreadNotificationCountProvider = StreamProvider<int>((ref) {
  return ref.read(notificationServiceProvider).getJumlahBelumDibaca();
});

final notificationStreamProvider = StreamProvider<QuerySnapshot>((ref) {
  return ref.read(notificationServiceProvider).getNotifikasiStream();
});
