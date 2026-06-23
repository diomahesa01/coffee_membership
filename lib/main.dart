import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'screens/home/login_screen.dart';
import 'screens/home/register_screen.dart';
import 'screens/home/main_navigation_screen.dart';
import 'screens/home/qr_screen.dart';
import 'screens/home/transaksi_screen.dart';
import 'screens/home/reward_screen.dart';
import 'screens/home/referral_screen.dart';
import 'screens/home/profile_screen.dart';
import 'screens/home/promo_screen.dart';
import 'screens/home/challenge_screen.dart';
import 'screens/home/aktivasi_membership_screen.dart';
import 'screens/home/notification_screen.dart';
import 'screens/admin/admin_screen.dart';
import 'screens/home/forgot_password_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print("STEP 1 - App Started");

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    print("STEP 2 - Firebase Initialized");

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    print("STEP 3 - Background Handler Registered");

    // Sementara NONAKTIFKAN dulu
    // await NotificationService().initialize();

    print("STEP 4 - Before runApp");

    runApp(const MyApp());

    print("STEP 5 - After runApp");
  } catch (e, stackTrace) {
    print("ERROR SAAT STARTUP:");
    print(e);
    print(stackTrace);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    print("MyApp BUILD");

    return MaterialApp(
      title: 'Coffee Membership',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        useMaterial3: true,
      ),

      initialRoute: '/',

      routes: {
        '/': (context) {
          print("OPEN LOGIN SCREEN");
          return const LoginScreen();
        },

        '/register': (context) => const RegisterScreen(),

        '/home': (context) => const MainNavigationScreen(),

        '/qr': (context) => const QrScreen(),

        '/transaksi': (context) => const TransaksiScreen(),

        '/reward': (context) => const RewardScreen(),

        '/referral': (context) => const ReferralScreen(),

        '/profile': (context) => const ProfileScreen(),

        '/promo': (context) => const PromoScreen(),

        '/challenge': (context) => const ChallengeScreen(),

        '/aktivasi-membership': (context) => const AktivasiMembershipScreen(),

        '/notifikasi': (context) => const NotificationScreen(),

        '/admin': (context) => const AdminScreen(),

        '/forgot-password': (context) => const ForgotPasswordScreen(),
      },
    );
  }
}
