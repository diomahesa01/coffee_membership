import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';
import 'features/cashier/models/cashier_settings.dart';
import 'features/cashier/providers/cashier_provider.dart';

// Import Halaman Splash Screen Baru
import 'screens/splash/splash_screen.dart'; 

import 'screens/home/login_screen.dart';
import 'screens/home/register_screen.dart';
import 'screens/home/main_navigation_screen.dart';
import 'screens/home/guest_screen.dart';
import 'screens/home/qr_screen.dart';
import 'screens/home/transaksi_screen.dart';
import 'screens/home/reward_screen.dart';
import 'screens/home/referral_screen.dart';
import 'screens/home/profile_screen.dart';
import 'screens/home/promo_screen.dart';
import 'screens/home/challenge_screen.dart';
import 'screens/home/event_screen.dart';
import 'screens/home/aktivasi_membership_screen.dart';
import 'screens/home/notification_screen.dart';
import 'screens/admin/admin_screen.dart';
import 'screens/home/forgot_password_screen.dart';
import 'features/cashier/screens/cashier_shell_screen.dart';
import 'features/wallet/screens/wallet_screen.dart';
import 'features/coupons/screens/coupon_screen.dart';
import 'features/stamp_card/screens/stamp_card_screen.dart';
import 'features/loyalty/screens/loyalty_level_screen.dart';
import 'features/achievements/screens/achievement_screen.dart';
import 'features/gamification/screens/gamification_screen.dart';
import 'features/coffee_passport/screens/passport_screen.dart';
import 'features/subscriptions/screens/subscription_screen.dart';
import 'features/ai_recommendations/screens/ai_insights_screen.dart';
import 'features/ai_recommendations/screens/smart_campaign_screen.dart';
import 'features/ai_recommendations/screens/predictive_analytics_screen.dart';
import 'features/ai_recommendations/services/feature_flag_service.dart';

// Import Halaman Onboarding Screen Baru
import 'screens/onboarding/onboarding_screen.dart';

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

    await initializeDateFormatting('id_ID');

    runApp(const ProviderScope(child: MyApp()));

    // Deferred: seed default flags tanpa blocking startup / splash screen
    FeatureFlagService().seedDefaultFlags().catchError((_) {});

    print("STEP 4 - After runApp");
  } catch (e, stackTrace) {
    print("ERROR SAAT STARTUP:");
    print(e);
    print(stackTrace);
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    print("MyApp BUILD");

    final settings = ref.watch(cashierSettingsProvider);

    return MaterialApp(
      title: 'Coffee Membership',
      debugShowCheckedModeBanner: false,

      locale: settings.flutterLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.theme == CashierThemeOption.dark
          ? ThemeMode.dark
          : ThemeMode.light,

      // 1. Mengubah rute awal aplikasi ke halaman Splash Screen
      initialRoute: '/splash',

      routes: {
        // 2. Mendaftarkan rute Splash Screen
        '/splash': (context) {
          print("OPEN SPLASH SCREEN");
          return const SplashScreen();
        },

        // 3. Mendaftarkan rute Onboarding Screen
        '/onboarding': (context) {
          print("OPEN ONBOARDING SCREEN");
          return const OnboardingScreen();
        },

        '/': (context) {
          print("OPEN LOGIN SCREEN");
          return const LoginScreen();
        },

        '/register': (context) => const RegisterScreen(),

        '/guest': (context) => const GuestScreen(),

        '/home': (context) => const MainNavigationScreen(),

        '/qr': (context) => const QrScreen(),

        '/transaksi': (context) => const TransaksiScreen(),

        '/reward': (context) => const RewardScreen(),

        '/referral': (context) => const ReferralScreen(),

        '/profile': (context) => const ProfileScreen(),

        '/promo': (context) => const PromoScreen(),

        '/challenge': (context) => const ChallengeScreen(),

        '/event': (context) => const EventScreen(),

        '/aktivasi-membership': (context) => const AktivasiMembershipScreen(),

        '/notifikasi': (context) => const NotificationScreen(),

        '/admin': (context) => const AdminScreen(),

        '/forgot-password': (context) => const ForgotPasswordScreen(),

        '/kasir': (context) => const CashierShellScreen(),

        '/wallet': (context) => const WalletScreen(),
        '/coupons': (context) => const CouponScreen(),
        '/stamp-card': (context) => const StampCardScreen(),
        '/loyalty-levels': (context) => const LoyaltyLevelScreen(),
        '/achievements': (context) => const AchievementScreen(),
        '/gamification': (context) => const GamificationScreen(),
        '/passport': (context) => const PassportScreen(),
        '/subscriptions': (context) => const SubscriptionScreen(),
        '/ai-insights': (context) => const AIInsightsScreen(),
        '/smart-campaign': (context) => const SmartCampaignScreen(),
        '/predictive-analytics': (context) => const PredictiveAnalyticsScreen(),
      },
    );
  }
}