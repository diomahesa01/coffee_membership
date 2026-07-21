import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; // Tambahkan package intl di pubspec.yaml
import '../../providers/user_provider.dart';
import '../../models/transaksi_model.dart';

class RiwayatTransaksiScreen extends ConsumerWidget {
  final String uid;
  final String? filterTipe;
  const RiwayatTransaksiScreen({super.key, required this.uid, this.filterTipe});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: Text(
          filterTipe == null ? 'Riwayat Transaksi' : 'Riwayat E-Wallet',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
      ),
      body: StreamBuilder<List<TransaksiModel>>(
        stream: ref.read(userServiceProvider).getRiwayatTransaksi(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final list = snapshot.data!
              .where((t) => filterTipe == null || t.tipe == filterTipe)
              .toList();
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final t = list[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.tipe, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                        Text(DateFormat('dd MMM yyyy, HH:mm').format(t.tanggal), style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                    Text(
                      t.tipe == 'Top Up' ? '+ Rp ${t.nominal}' : '- Rp ${t.nominal}',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: t.tipe == 'Top Up' ? Colors.green : Colors.red),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}