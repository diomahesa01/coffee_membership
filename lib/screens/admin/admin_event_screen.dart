import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'admin_promo_screen.dart';
import 'admin_challenge_screen.dart';
import 'admin_notification_screen.dart';
import '../../constants/admin_design.dart';

class AdminEventScreen extends ConsumerStatefulWidget {
  const AdminEventScreen({super.key});

  @override
  ConsumerState<AdminEventScreen> createState() => _AdminEventScreenState();
}

class _AdminEventScreenState extends ConsumerState<AdminEventScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            labelColor: AdminStyle.primary,
            unselectedLabelColor: AdminStyle.muted,
            labelStyle: GoogleFonts.montserrat(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            unselectedLabelStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            indicatorColor: AdminStyle.primary,
            indicatorWeight: 3,
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 16),
            tabs: const [
              Tab(text: 'Promo'),
              Tab(text: 'Challenge'),
              Tab(text: 'Notifikasi'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: const [
              AdminPromoScreen(),
              AdminChallengeScreen(),
              AdminNotificationScreen(),
            ],
          ),
        ),
      ],
    );
  }
}
