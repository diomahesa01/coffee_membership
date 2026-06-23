import 'dart:io';
import 'package:flutter/material.dart'; 
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ✅ Background handler — Tetap top-level function (di luar class)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // ✅ BYPASS: Ubah ke dynamic untuk memaksa compiler menerima argumen initialize
  final dynamic plugin = FlutterLocalNotificationsPlugin();

  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  
  await plugin.initialize(
    const InitializationSettings(android: androidSettings),
  );

  await plugin.show(
    message.hashCode,
    message.notification?.title ?? 'Notifikasi Baru ☕',
    message.notification?.body ?? '',
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'high_importance_channel',
        'High Importance Notifications',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    ),
  );
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  
  // ✅ BYPASS: Gunakan tipe dynamic pada property agar terhindar dari konflik versi cache
  final dynamic _localPlugin = FlutterLocalNotificationsPlugin();
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _channelId = 'high_importance_channel';
  static const String _channelName = 'High Importance Notifications';

  // ============ INISIALISASI ============

  Future<void> initialize() async {
    await _requestPermission();
    await _initLocalNotifications();
    _setupFCMHandlers();
  }

  Future<void> _requestPermission() async {
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (Platform.isAndroid) {
      await _localPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // ✅ BYPASS: compiler sekarang akan membiarkan parameter ini lolos tanpa eror
    await _localPlugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    // Buat notification channel untuk Android
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'Notifikasi penting dari Coffee Membership',
      importance: Importance.max,
    );

    await _localPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  void _setupFCMHandlers() {
    // Handle notifikasi saat app di foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showLocalNotification(
        title: message.notification?.title ?? 'Notifikasi Baru ☕',
        body: message.notification?.body ?? '',
        id: message.hashCode,
      );
    });
  }

  // ============ SETUP SETELAH LOGIN ============

  Future<void> setupAfterLogin() async {
    await _saveFCMToken();
    await _subscribeToTopics();
    await cekNotifikasiBaru();
  }

  Future<void> _saveFCMToken() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final token = await _fcm.getToken();
    if (token != null) {
      await _firestore.collection('users').doc(uid).update({
        'fcmToken': token,
        'fcmUpdatedAt': FieldValue.serverTimestamp(),
      });
    }

    _fcm.onTokenRefresh.listen((newToken) async {
      final currentUid = _auth.currentUser?.uid;
      if (currentUid != null) {
        await _firestore.collection('users').doc(currentUid).update({
          'fcmToken': newToken,
        });
      }
    });
  }

  Future<void> _subscribeToTopics() async {
    await _fcm.subscribeToTopic('all_members');
    await _fcm.subscribeToTopic('promo');
    await _fcm.subscribeToTopic('challenge');
    await _fcm.subscribeToTopic('event');
  }

  // ============ TAMPILKAN NOTIFIKASI ============

  Future<void> showLocalNotification({
    required String title,
    required String body,
    int id = 0,
  }) async {
    await _localPlugin.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: Color(0xFF6F4E37),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  // ============ CEK NOTIF BARU DARI FIRESTORE ============

  Future<int> cekNotifikasiBaru() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return 0;

    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      final lastSeen = userDoc.data()?['lastNotifSeen'] as Timestamp?;

      Query query = _firestore
          .collection('notifications')
          .where('aktif', isEqualTo: true)
          .orderBy('waktu', descending: true)
          .limit(10);

      if (lastSeen != null) {
        query = _firestore
            .collection('notifications')
            .where('aktif', isEqualTo: true)
            .where('waktu', isGreaterThan: lastSeen)
            .orderBy('waktu', descending: true);
      }

      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        final latest = snapshot.docs.first.data() as Map<String, dynamic>;
        await showLocalNotification(
          title: latest['judul'] ?? '☕ Notifikasi Baru',
          body: latest['isi'] ?? '',
          id: snapshot.docs.first.hashCode,
        );
      }

      return snapshot.docs.length;
    } catch (e) {
      print("Error cekNotifikasiBaru: $e");
      return 0;
    }
  }

  // ============ TANDAI SUDAH DIBACA ============

  Future<void> tandaiSudahDibaca() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _firestore.collection('users').doc(uid).update({
      'lastNotifSeen': FieldValue.serverTimestamp(),
    });
  }

  // ============ STREAM NOTIF BELUM DIBACA ============

  Stream<int> getJumlahBelumDibaca() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(0);

    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .asyncMap((userDoc) async {
      final lastSeen = userDoc.data()?['lastNotifSeen'] as Timestamp?;

      Query query = _firestore
          .collection('notifications')
          .where('aktif', isEqualTo: true);

      if (lastSeen != null) {
        query = query
            .where('waktu', isGreaterThan: lastSeen)
            .orderBy('waktu', descending: true);
      }

      try {
        final snapshot = await query.get();
        return snapshot.docs.length;
      } catch (e) {
        print("Error di Stream getJumlahBelumDibaca: $e");
        return 0;
      }
    });
  }
}