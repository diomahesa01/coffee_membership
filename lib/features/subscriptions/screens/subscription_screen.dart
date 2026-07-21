import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/subscription_model.dart';
import '../services/subscription_service.dart';
import '../../../providers/subscription_provider.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  static const _kGreen = Color(0xFF1B3A2D);
  static const _kWhiteBg = Color(0xFFFFFFFF);
  static const _kPaper = Color(0xFFFFFBF5);
  static const _kInk = Color(0xFF1B3A2D);
  static const _kMuted = Color(0xFF9B8E85);
  static const _kGoldLight = Color(0xFFE6B875);
  static const _kGoldDark = Color(0xFF9A6E32);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plansAsync = ref.watch(subscriptionPlansProvider);
    final mySubAsync = ref.watch(userSubscriptionProvider);
    final service = ref.read(subscriptionServiceProvider);

    return Scaffold(
      backgroundColor: _kWhiteBg,
      appBar: AppBar(
        title: Text(
          'Langganan',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _kGreen,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: mySubAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: _kGreen)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (mySub) {
          return plansAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: _kGreen)),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (plans) {
              return ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  if (mySub != null) _activeSubscriptionCard(mySub, service, ref),
                  if (mySub != null) const SizedBox(height: 20),
                  if (plans.isEmpty)
                    _emptyState()
                  else
                    ...plans.map((plan) => _planCard(plan, service, mySub)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _activeSubscriptionCard(UserSubscriptionModel sub, SubscriptionService service, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_kGreen, Color(0xFF2C5E49)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _kGreen.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                sub.planNama,
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'AKTIF',
                  style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              Text(
                'Sisa ${sub.sisaHari} hari',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                service.cancelSubscription();
                ref.invalidate(userSubscriptionProvider);
              },
              icon: const Icon(Icons.cancel_outlined, size: 16),
              label: const Text('Batalkan Langganan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white30),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _planCard(SubscriptionPlanModel plan, SubscriptionService service, UserSubscriptionModel? mySub) {
    final isActive = mySub?.planId == plan.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kPaper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? _kGoldLight : _kGreen.withOpacity(0.06),
          width: isActive ? 2 : 1,
        ),
        boxShadow: isActive
            ? [BoxShadow(color: _kGoldLight.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                plan.nama,
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: _kInk,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _kGreen.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  plan.hargaBulanan > 0
                      ? 'Rp ${plan.hargaBulanan}/bln'
                      : 'GRATIS',
                  style: GoogleFonts.poppins(
                    color: _kGoldDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          if (plan.deskripsi.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              plan.deskripsi,
              style: GoogleFonts.poppins(color: _kMuted, fontSize: 12),
            ),
          ],
          if (plan.benefits.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...plan.benefits.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: _kGreen, size: 14),
                      const SizedBox(width: 8),
                      Text(b, style: GoogleFonts.poppins(color: _kInk, fontSize: 12)),
                    ],
                  ),
                )),
          ],
          if (plan.poinBonus > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.stars_rounded, color: _kGoldDark, size: 14),
                const SizedBox(width: 4),
                Text(
                  'Bonus ${plan.poinBonus} poin',
                  style: GoogleFonts.poppins(color: _kGoldDark, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isActive ? null : () {
                service.subscribe(plan.id);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive ? Colors.green : _kGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                isActive ? 'Langganan Aktif' : 'Langganan Sekarang',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          children: [
            Icon(Icons.card_membership_outlined, color: _kMuted.withOpacity(0.4), size: 60),
            const SizedBox(height: 16),
            Text(
              'Belum ada paket langganan',
              style: GoogleFonts.poppins(color: _kMuted, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
