import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/passport_model.dart';
import '../../../providers/passport_provider.dart';

class PassportScreen extends ConsumerWidget {
  const PassportScreen({super.key});

  static const _kGreen = Color(0xFF1B3A2D);
  static const _kWhiteBg = Color(0xFFFFFFFF);
  static const _kPaper = Color(0xFFFFFBF5);
  static const _kInk = Color(0xFF1B3A2D);
  static const _kMuted = Color(0xFF9B8E85);
  static const _kGoldLight = Color(0xFFE6B875);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outletsAsync = ref.watch(outletsStreamProvider);
    final visitsAsync = ref.watch(passportVisitsProvider);

    return Scaffold(
      backgroundColor: _kWhiteBg,
      appBar: AppBar(
        title: Text(
          'Coffee Passport',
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
      body: outletsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: _kGreen)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (outlets) {
          return visitsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: _kGreen)),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (visits) {
              final visitedIds = visits.map((v) => v.outletId).toSet();

              return ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  _header(outlets.length, visitedIds.length),
                  const SizedBox(height: 24),
                  if (outlets.isEmpty)
                    _emptyState()
                  else
                    ...outlets.map((outlet) => _outletCard(outlet, visitedIds.contains(outlet.id))),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _header(int total, int visited) {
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
      child: Row(
        children: [
          const Icon(Icons.map_rounded, color: _kGoldLight, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$visited / $total',
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'Outlet Dikunjungi',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
              ),
            ],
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
            Icon(Icons.map_outlined, color: _kMuted.withOpacity(0.4), size: 60),
            const SizedBox(height: 16),
            Text(
              'Belum ada outlet tersedia',
              style: GoogleFonts.poppins(color: _kMuted, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _outletCard(OutletModel outlet, bool visited) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kPaper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: visited ? _kGoldLight.withOpacity(0.4) : _kGreen.withOpacity(0.06),
          width: visited ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: visited ? _kGoldLight.withOpacity(0.15) : _kGreen.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              visited ? Icons.local_cafe_rounded : Icons.room_outlined,
              color: visited ? const Color(0xFF9A6E32) : _kMuted,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  outlet.nama,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: _kInk,
                  ),
                ),
                if (outlet.kota.isNotEmpty)
                  Text(
                    outlet.kota,
                    style: GoogleFonts.poppins(color: _kMuted, fontSize: 11),
                  ),
              ],
            ),
          ),
          if (visited)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.check_circle, color: Colors.green, size: 20),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _kGreen.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Belum',
                style: GoogleFonts.poppins(color: _kMuted, fontSize: 10),
              ),
            ),
        ],
      ),
    );
  }
}
