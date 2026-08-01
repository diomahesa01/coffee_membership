import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../utils/formatters.dart';
import '../models/shift_model.dart';
import '../providers/cashier_provider.dart';
import 'shift_detail_screen.dart';

class ShiftHistoryScreen extends ConsumerStatefulWidget {
  const ShiftHistoryScreen({super.key});

  @override
  ConsumerState<ShiftHistoryScreen> createState() => _ShiftHistoryScreenState();
}

class _ShiftHistoryScreenState extends ConsumerState<ShiftHistoryScreen> {
  int _retryKey = 0;

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(cashierAuthProvider).getCurrentUid();
    final service = ref.read(cashierShiftServiceProvider);
    final stream = service.getShiftHistory(uid);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Riwayat Shift',
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700, fontSize: 18)),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: StreamBuilder<List<CashierShift>>(
        key: ValueKey('shift_history_$_retryKey'),
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            final error = snapshot.error;
            debugPrint('[SHIFT HISTORY ERROR] ===== LOAD FAILED =====');
            debugPrint('[SHIFT HISTORY ERROR] Type: ${error.runtimeType}');
            debugPrint('[SHIFT HISTORY ERROR] Message: $error');
            if (error is FirebaseException) {
              debugPrint('[SHIFT HISTORY ERROR] Code: ${error.code}');
              debugPrint('[SHIFT HISTORY ERROR] Message: ${error.message}');
            }
            return _buildErrorState();
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF3E2723)),
            );
          }

          final shifts = snapshot.data!;
          if (shifts.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: shifts.length,
            itemBuilder: (context, index) =>
                _ShiftCard(shift: shifts[index]),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 56, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text(
            'Belum ada riwayat shift',
            style: GoogleFonts.dmSans(
              color: Colors.grey[500],
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Semua shift Anda akan muncul di sini.',
            style: GoogleFonts.dmSans(
              color: Colors.grey[400],
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 56, color: Colors.red[300]),
          const SizedBox(height: 12),
          Text(
            'Gagal memuat riwayat shift.',
            style: GoogleFonts.dmSans(
              color: Colors.grey[600],
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => setState(() => _retryKey++),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                'Coba Lagi',
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShiftCard extends StatelessWidget {
  final CashierShift shift;

  const _ShiftCard({required this.shift});

  @override
  Widget build(BuildContext context) {
    final isOpen = shift.isOpen;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ShiftDetailScreen(shift: shift),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOpen
                        ? Colors.green[50]
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isOpen ? 'AKTIF' : 'SELESAI',
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isOpen ? Colors.green[700] : Colors.grey[600],
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right_rounded,
                    color: Colors.grey[400], size: 20),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              DateFormat('EEEE, dd MMMM yyyy', 'id').format(shift.date),
              style: GoogleFonts.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF3E2723),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.person_rounded, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text(
                  shift.cashierName,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.access_time_rounded,
                    size: 14, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text(
                  '${DateFormat('HH:mm', 'id').format(shift.startTime)} - '
                  '${shift.endTime != null ? DateFormat('HH:mm', 'id').format(shift.endTime!) : '...'}',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: _miniStat(
                    'Penjualan',
                    Formatters.currency(shift.totalSales),
                  ),
                ),
                Container(width: 1, height: 32, color: Colors.grey[200]),
                Expanded(
                  child: _miniStat(
                    'Modal Awal',
                    Formatters.currency(shift.openingBalance),
                  ),
                ),
                Container(width: 1, height: 32, color: Colors.grey[200]),
                Expanded(
                  child: _miniStat(
                    'Selisih',
                    shift.difference == null
                        ? '-'
                        : (shift.difference == 0
                            ? 'Rp 0'
                            : '${shift.difference! > 0 ? '+' : '-'}Rp '
                                '${NumberFormat('#,###', 'id_ID').format(shift.difference!.abs())}'),
                    color: shift.difference == null
                        ? Colors.grey[600]
                        : (shift.difference! < 0
                            ? Colors.red[700]
                            : Colors.green[700]),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniStat(String label, String value, {Color? color}) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color ?? const Color(0xFF3E2723),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 10,
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }
}
