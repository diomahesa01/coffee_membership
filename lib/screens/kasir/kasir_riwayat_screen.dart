import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/kasir_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/kasir_header.dart';

class KasirRiwayatScreen extends ConsumerWidget {
  const KasirRiwayatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Container(
      color: const Color(0xFFF5F0E6),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: const KasirHeader(
              title: 'Riwayat Transaksi',
              subtitle: 'Transaksi yang kamu proses hari ini',
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: StreamBuilder<List<Map<String, dynamic>>>(
              stream: ref.read(kasirServiceProvider).getRiwayatKasir(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: CircularProgressIndicator(
                            color: Color(0xFF1B3827)),
                      ),
                    ),
                  );
                }

                final riwayat = snapshot.data ?? [];

                if (riwayat.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Column(
                        children: [
                          const SizedBox(height: 40),
                          Icon(Icons.receipt_long_rounded,
                              color: Colors.grey.shade300, size: 64),
                          const SizedBox(height: 16),
                          Text('Belum ada transaksi',
                              style: GoogleFonts.playfairDisplay(
                                  color: Colors.grey, fontSize: 16)),
                          const SizedBox(height: 8),
                          Text('Transaksi yang kamu proses akan muncul di sini',
                              style: GoogleFonts.dmSans(
                                  color: Colors.grey, fontSize: 13),
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final data = riwayat[index];
                      final tanggal =
                          (data['tanggal'] as Timestamp?)?.toDate();
                      final waktuStr =
                          tanggal != null ? Formatters.dateTime(tanggal) : '-';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1B3827)
                                    .withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                  Icons.receipt_long_rounded,
                                  color: Color(0xFF1B3827),
                                  size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['namaMember'] ?? 'Member',
                                    style: GoogleFonts.dmSans(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: const Color(0xFF1A0A00)),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    data['keterangan'] ??
                                        'Transaksi di kasir',
                                    style: GoogleFonts.dmSans(
                                        color: Colors.grey, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    waktuStr,
                                    style: GoogleFonts.dmSans(
                                        color: Colors.grey.shade400,
                                        fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                  Text(
                                    Formatters.currency(data['nominal'] ?? 0),
                                    style: GoogleFonts.dmSans(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: const Color(0xFF1A0A00)),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1B3827)
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Text(
                                    '+${data['poinDiberikan'] ?? 0} poin',
                                    style: GoogleFonts.dmSans(
                                        color: const Color(0xFF1B3827),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                    childCount: riwayat.length,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}