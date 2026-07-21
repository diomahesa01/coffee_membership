import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'promo_screen.dart';
import 'challenge_screen.dart';
import 'notification_screen.dart';

class EventScreen extends ConsumerWidget {
  const EventScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFF1B3A2D),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1B3A2D),
          elevation: 0,
          foregroundColor: Colors.white,
          title: Text(
            'Event',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              letterSpacing: 1,
            ),
          ),
          centerTitle: true,
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            labelStyle: GoogleFonts.montserrat(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            unselectedLabelStyle: GoogleFonts.montserrat(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            indicatorColor: const Color(0xFFE6B875),
            indicatorWeight: 3,
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 16),
            tabs: const [
              Tab(text: 'Promo'),
              Tab(text: 'Challenge'),
              Tab(text: 'Notifikasi'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PromoView(),
            ChallengeView(),
            NotificationView(),
          ],
        ),
      ),
    );
  }
}
