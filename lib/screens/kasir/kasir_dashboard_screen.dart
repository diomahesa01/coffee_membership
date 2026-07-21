import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/kasir_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/kasir_header.dart';

class KasirDashboardScreen extends ConsumerStatefulWidget {
  final VoidCallback? onRiwayatTap;

  const KasirDashboardScreen({super.key, this.onRiwayatTap});

  @override
  ConsumerState<KasirDashboardScreen> createState() => _KasirDashboardScreenState();
}

class _KasirDashboardScreenState extends ConsumerState<KasirDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final service = ref.read(kasirServiceProvider);

    return Container(
      color: const Color(0xFFF5F0E6),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: KasirHeader(
              title: 'Dashboard Kasir',
              subtitle: 'Ringkasan aktivitas hari ini',
              child: StreamBuilder<Map<String, dynamic>>(
                stream: service.getTodaySummary(),
                builder: (context, snapshot) {
                  final data = snapshot.data ?? {};
                  return Column(
                    children: [
                      Row(
                        children: [
                          _summaryCard(
                            icon: Icons.receipt_long_rounded,
                            label: 'Transaksi',
                            value: '${data['count'] ?? 0}',
                            flex: 1,
                          ),
                          const SizedBox(width: 12),
                          _summaryCard(
                            icon: Icons.monetization_on_rounded,
                            label: 'Total',
                            value: Formatters.currency(data['total'] ?? 0),
                            flex: 2,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _summaryCard(
                            icon: Icons.stars_rounded,
                            label: 'Poin Diberikan',
                            value: '${data['poin'] ?? 0}',
                            flex: 1,
                          ),
                          const SizedBox(width: 12),
                          _summaryCard(
                            icon: Icons.people_rounded,
                            label: 'Member Dilayani',
                            value: '${data['memberCount'] ?? 0}',
                            flex: 1,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Shift Status Card
                  StreamBuilder<Map<String, dynamic>?>(
                    stream: service.getActiveShift(),
                    builder: (context, snapshot) {
                      final shift = snapshot.data;
                      final isOpen = shift != null;
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: isOpen
                            ? BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF1B3827), Color(0xFF254D38)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF1B3827).withValues(alpha: 0.1),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              )
                            : BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isOpen
                                    ? Colors.white.withValues(alpha: 0.15)
                                    : const Color(0xFF1B3827).withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                isOpen ? Icons.play_circle_rounded : Icons.pause_circle_rounded,
                                color: isOpen ? Colors.greenAccent : Colors.grey,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isOpen ? 'Shift Sedang Berjalan' : 'Shift Belum Dibuka',
                                    style: GoogleFonts.dmSans(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: isOpen ? Colors.white : const Color(0xFF1A0A00),
                                    ),
                                  ),
                                  if (isOpen) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Kas Awal: ${Formatters.currency(shift['initialCash'] ?? 0)}',
                                      style: GoogleFonts.dmSans(
                                        color: Colors.white.withValues(alpha: 0.6),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: isOpen
                                    ? Colors.white.withValues(alpha: 0.15)
                                    : const Color(0xFF1B3827),
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Text(
                                isOpen ? 'Aktif' : 'Tutup',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isOpen ? Colors.white : Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String label,
    required String value,
    required int flex,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white70, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.playfairDisplay(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.dmSans(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

}
