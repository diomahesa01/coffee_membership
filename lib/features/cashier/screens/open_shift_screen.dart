import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../utils/formatters.dart';
import '../providers/cashier_provider.dart';

class OpenShiftScreen extends ConsumerStatefulWidget {
  const OpenShiftScreen({super.key});

  @override
  ConsumerState<OpenShiftScreen> createState() => _OpenShiftScreenState();
}

class _OpenShiftScreenState extends ConsumerState<OpenShiftScreen> {
  final _modalController = TextEditingController();
  bool _isProcessing = false;
  String? _errorMessage;

  final _quickNominals = [0, 100000, 200000, 500000, 1000000];

  @override
  void dispose() {
    _modalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.read(cashierAuthProvider).getCurrentUser();
    final cashierName = user?.displayName ?? 'Kasir';
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E2723).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.lock_open_rounded,
                      color: Color(0xFF3E2723), size: 36),
                ),
                const SizedBox(height: 20),
                Text(
                  'Buka Shift',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF3E2723),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mulai sesi kerja Anda',
                  style: GoogleFonts.dmSans(
                    color: Colors.grey[500],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow('Kasir', cashierName, Icons.person_rounded),
                      const SizedBox(height: 14),
                      _infoRow(
                        'Tanggal',
                        DateFormat('EEEE, dd MMMM yyyy', 'id').format(now),
                        Icons.calendar_today_rounded,
                      ),
                      const SizedBox(height: 14),
                      _infoRow(
                        'Jam Mulai',
                        DateFormat('HH:mm', 'id').format(now),
                        Icons.access_time_rounded,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Modal Awal',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _modalController,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.dmSans(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF3E2723),
                        ),
                        decoration: InputDecoration(
                          prefixText: 'Rp ',
                          prefixStyle: GoogleFonts.dmSans(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF3E2723),
                          ),
                          hintText: '0',
                          hintStyle: GoogleFonts.dmSans(
                            fontSize: 24,
                            color: Colors.grey[300],
                            fontWeight: FontWeight.w700,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF3E2723).withValues(alpha: 0.04),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: Color(0xFF3E2723)),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 18),
                        ),
                        onChanged: (v) {
                          setState(() => _errorMessage = null);
                        },
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _quickNominals.map((nominal) {
                          return GestureDetector(
                            onTap: () {
                              _modalController.text =
                                  nominal == 0 ? '' : NumberFormat('#,###', 'id_ID').format(nominal);
                              setState(() => _errorMessage = null);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3E2723).withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: Text(
                                nominal == 0 ? 'Kosong' : Formatters.currency(nominal),
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF3E2723),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline,
                                  color: Colors.red[700], size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: GoogleFonts.dmSans(
                                    color: Colors.red[700],
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: _isProcessing ? null : _openShift,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                      ),
                      borderRadius: BorderRadius.circular(50),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3E2723).withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: _isProcessing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.lock_open_rounded,
                                    color: Colors.white, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Buka Shift',
                                  style: GoogleFonts.dmSans(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF3E2723).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
          ),
          child:
              Icon(icon, color: const Color(0xFF3E2723), size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.dmSans(
                      fontSize: 11, color: Colors.grey[500])),
              const SizedBox(height: 2),
              Text(value,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF3E2723),
                  )),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openShift() async {
    final raw = _modalController.text.replaceAll('.', '');
    final modal = int.tryParse(raw) ?? 0;

    if (raw.isEmpty) {
      setState(() => _errorMessage = 'Modal awal wajib diisi.');
      return;
    }

    if (modal < 0) {
      setState(() => _errorMessage = 'Modal awal tidak boleh negatif.');
      return;
    }

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final user = ref.read(cashierAuthProvider).getCurrentUser();
      final uid = user?.uid ?? '';
      final cashierName = user?.displayName ?? 'Kasir';

      final shiftService = ref.read(cashierShiftServiceProvider);
      final shift = await shiftService.openShift(
        cashierUid: uid,
        cashierName: cashierName,
        openingBalance: modal,
      );

      ref.read(activeShiftProvider.notifier).setShift(shift);

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on FirebaseException catch (e) {
      setState(() {
        _errorMessage = 'Database error: ${e.message}';
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isProcessing = false;
      });
    }
  }
}
