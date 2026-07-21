import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/promo_carousel.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../top_up/top_up_screen.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/ai_recommendations/widgets/personalized_section.dart';
import '../../features/ai_recommendations/widgets/smart_reward_suggestions.dart';
import '../../providers/user_provider.dart';
import '../../providers/ai_provider.dart';
import 'riwayat_pesanan_screen.dart';
import '../../models/reward_model.dart';
import 'informasi_tier_screen.dart';

// ─── Token Warna Premium Minimalist White (MATCHED TO LOGIN & SIGN UP) ──────
const Color _bgLight = Color(0xFFFFFFFF);
const Color _creamBg = Color(0xFFF2F2F7);
const Color _cardBg = Color(0xFFFFFFFF);
const Color _fieldBg = Color(0xFFF2F2F7);

const Color _primaryDark = Color(0xFF04383F); // Teal Gelap
const Color _accent = Color(0xFFC9967A);      // Rose Gold
const Color _textMuted = Color(0xFF8E8E93);    // iOS Muted Gray

// ─── DASHBOARD VIEW ──────────────────────────────────────────────────────────
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _aiEnabled = false;
  bool _saldoHidden = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _cekBirthdayReward();
      await _cekPromoBaru();
      final enabled = await ref.read(featureFlagServiceProvider).isEnabled('ai_recommendations');
      if (mounted) setState(() => _aiEnabled = enabled);
    });
  }

  // ─── Birthday dialog (Cupertino Style) ──────────────────────────────────────
  Future<void> _cekBirthdayReward() async {
    final hasil = await ref.read(userServiceProvider).cekBirthdayReward();

    if (hasil is Map<String, dynamic>) {
      await _tampilkanBirthdayDialog(
        hasil['bonusPoin'],
        hasil['poinBaru']
      );
    } else {
      print("Tidak ada birthday reward.");
    }
  }

  Future<void> _tampilkanBirthdayDialog(int bonusPoin, int poinBaru) {
    return showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('🎂🎉🎁\nSelamat Ulang Tahun!'),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Semoga harimu menyenangkan!\nIni hadiah spesial dari kami ☕',
                style: GoogleFonts.poppins(fontSize: 13, color: _textMuted),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.stars, color: Color(0xFFFFD700), size: 32),
                    const SizedBox(height: 6),
                    Text(
                      '+$bonusPoin Poin',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Birthday Reward',
                      style: GoogleFonts.poppins(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total poin:',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: _primaryDark,
                    ),
                  ),
                  Text(
                    '$poinBaru Poin',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: _primaryDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Terima Kasih! 🎉',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: _accent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Promo dialog (Cupertino Style) ──────────────────────────────────────────
  Future<void> _cekPromoBaru() async {
    final promo = await ref.read(userServiceProvider).cekPromoBaru();
    if (!mounted) return;
    if (promo != null) {
      await _tampilkanPromoDialog(
        promo['judul'],
        promo['deskripsi'],
        promo['kategori'],
      );
    }
  }

  Future<void> _tampilkanPromoDialog(
    String judul,
    String deskripsi,
    String kategori,
  ) {
    return showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(judul),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                deskripsi,
                style: GoogleFonts.poppins(fontSize: 13, color: _textMuted),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _primaryDark.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  kategori.toUpperCase(),
                  style: GoogleFonts.poppins(
                    color: _primaryDark,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: Text('Nanti', style: GoogleFonts.poppins(color: _textMuted)),
          ),
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/promo');
            },
            child: Text(
              'Lihat Promo',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: _accent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── DIALOG QR MEMBER ID UNTUK KASIR ─────────────────────────────────────────
  void _showMemberQRDialog(UserModel? user) {
    if (user == null) return;
    showCupertinoDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(
            'Member ID',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: _primaryDark,
            ),
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Tunjukkan QR Code ini ke Kasir saat bertransaksi untuk mengumpulkan poin.',
                  style: GoogleFonts.poppins(color: _textMuted, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SizedBox(
                    width: 170,
                    height: 170,
                    child: QrImageView(
                      data: user.uid.isNotEmpty ? user.uid : user.email,
                      version: QrVersions.auto,
                      size: 170.0,
                      gapless: false,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: _primaryDark,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: _primaryDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.nama,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: _primaryDark,
                  ),
                ),
                Text(
                  '${user.level} Member',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: _accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Tutup',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: _primaryDark,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ─── Reward Tukar dialogs (Cupertino Style) ──────────────────────────────────
  Future<void> _tampilkanKonfirmasiTukar(
    String namaReward,
    int poinDibutuhkan,
    int poinUser, [
    String? rewardId,
  ]) async {
    final bool? konfirmasi = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Tukar Reward'),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Kamu akan menukarkan poin untuk:',
                style: GoogleFonts.poppins(fontSize: 13, color: _textMuted),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _fieldBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      namaReward,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$poinDibutuhkan Poin',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _accent,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Sisa poin kamu:',
                    style: GoogleFonts.poppins(fontSize: 12, color: _textMuted),
                  ),
                  Text(
                    '${poinUser - poinDibutuhkan}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _primaryDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: GoogleFonts.poppins(color: _textMuted)),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Konfirmasi',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: _accent,
              ),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await _prosesReward(namaReward, poinDibutuhkan, rewardId);
    }
  }

  Future<void> _prosesReward(String namaReward, int poinDibutuhkan, [String? rewardId]) async {
    if (!mounted) return;
    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CupertinoActivityIndicator(color: _primaryDark, radius: 14),
      ),
    );

    try {
      await ref.read(userServiceProvider).tukarReward(
        rewardId: rewardId ?? namaReward,
        namaReward: namaReward,
        poinDibutuhkan: poinDibutuhkan,
      );

      if (!mounted) return;
      Navigator.pop(context); // tutup loading

      String kodeVoucherUnik =
          "COFFEE-REWARD-${DateTime.now().millisecondsSinceEpoch}";
      _showQRCodeDialog(context, kodeVoucherUnik);
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // tutup loading

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menukar reward. Silakan coba lagi.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFFF3B30),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  void _showQRCodeDialog(BuildContext context, String rewardCode) {
    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(
            'Tunjukkan ke Kasir',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: _primaryDark,
            ),
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Silakan scan QR Code ini di meja kasir untuk menukarkan reward Anda.',
                  style: GoogleFonts.poppins(color: _textMuted, fontSize: 13),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SizedBox(
                    width: 160,
                    height: 160,
                    child: QrImageView(
                      data: rewardCode,
                      version: QrVersions.auto,
                      size: 160.0,
                      gapless: false,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: _primaryDark,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: _primaryDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  rewardCode,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    fontSize: 13,
                    color: _accent,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Selesai',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: _primaryDark,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────
  String _sapaanWaktu() {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Good Morning ☕';
    if (jam < 15) return 'Good Afternoon ☀️';
    if (jam < 18) return 'Good Evening 🌤️';
    return 'Good Night 🌙';
  }

  String _formatRupiah(int angka) {
    final result = angka.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $result';
  }

  List<Color> _cardGradient(String level) {
    switch (level) {
      case 'Platinum':
        return [const Color(0xFF04383F), const Color(0xFF0A5C68)];
      case 'Gold':
        return [const Color(0xFFB8860B), const Color(0xFFD4AF37)];
      case 'Silver':
        return [const Color(0xFF708090), const Color(0xFFA9A9A9)];
      default: // Bronze
        return [const Color(0xFF8B4513), const Color(0xFFCD853F)];
    }
  }

  // ─── BUILD ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: SafeArea(
        child: ref.watch(currentUserStreamProvider).when(
          loading: () => const Center(
            child: CupertinoActivityIndicator(color: _accent, radius: 12),
          ),
          error: (e, _) => Center(
            child: Text(
              'Terjadi kesalahan',
              style: GoogleFonts.poppins(color: _textMuted),
            ),
          ),
          data: (user) {
            final level = user?.level ?? 'Bronze';
            final gradient = _cardGradient(level);

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Header Area
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                        child: _buildHeader(user),
                      ),
                      const SizedBox(height: 24),

                      // 2. Membership Card Area
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _buildMembershipCard(user, level, gradient),
                      ),
                      const SizedBox(height: 24),

                      // 3. PROMO CAROUSEL
                      const PromoCarousel(),
                      const SizedBox(height: 20),

                      // 4. Cream Content Area
                      Container(
                        width: double.infinity,
                        constraints: BoxConstraints(
                          minHeight: MediaQuery.of(context).size.height * 0.6,
                        ),
                        decoration: const BoxDecoration(
                          color: _creamBg,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                        child: Column(
                          children: [
                            _buildCreamContent(user, level),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ─── HEADER ──────────────────────────────────────────────────────────────────
  Widget _buildHeader(UserModel? user) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _sapaanWaktu(),
              style: GoogleFonts.poppins(
                color: _textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              user?.nama ?? 'Member',
              style: GoogleFonts.montserrat(
                color: _primaryDark,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RiwayatScreen()),
              ),
              child: _iconBox(Icons.receipt_long_rounded),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/profile'),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _primaryDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    user?.nama.isNotEmpty == true
                        ? user!.nama[0].toUpperCase()
                        : 'M',
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: _fieldBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: _primaryDark, size: 22),
    );
  }

  // ─── MEMBERSHIP CARD ─────────────────────────────────────────────────────────
  // ─── MEMBERSHIP CARD ─────────────────────────────────────────────────────────
  Widget _buildMembershipCard(
    UserModel? user,
    String level,
    List<Color> gradient,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const InformasiTierScreen(),
        ),
      ),
      child: Container(
        width: double.infinity,
        height: 215, // Dinaikkan untuk menampung progress tier
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Efek Lingkaran Estetik di Background Kartu
            Positioned(
              right: -20,
              top: -30,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.04),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // BARIS 1: LEVEL & TOMBOL QR
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$level MEMBER',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withOpacity(0.8),
                          letterSpacing: 2,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.qr_code_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'QR ID',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  
                  // BARIS 2: SALDO & POIN (Fokus Utama)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saldo Aktif',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: Text(
                                  _saldoHidden
                                      ? '---'
                                      : _formatRupiah(user?.saldo ?? 0),
                                  key: ValueKey(_saldoHidden),
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => setState(
                                    () => _saldoHidden = !_saldoHidden),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    _saldoHidden
                                        ? Icons.visibility_off_rounded
                                        : Icons.visibility_rounded,
                                    key: ValueKey(_saldoHidden),
                                    color: Colors.white.withOpacity(0.7),
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Poin',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '${user?.poin ?? 0}',
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  
                  // BARIS 3: PROGRESS MENUJU TIER BERIKUTNYA
                  _buildCardProgress(user?.totalTransaksi ?? 0, level),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardProgress(int totalTransaksi, String level) {
    final Map<String, Map<String, dynamic>> levelMap = {
      'Bronze': {'target': 500000, 'next': 'Silver'},
      'Silver': {'target': 2000000, 'next': 'Gold'},
      'Gold': {'target': 5000000, 'next': 'Platinum'},
    };

    if (!levelMap.containsKey(level)) {
      return Row(
        children: [
          const Icon(Icons.workspace_premium, color: Color(0xFFFFD700), size: 16),
          const SizedBox(width: 6),
          Text(
            'Level tertinggi tercapai! 🏆',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    final target = levelMap[level]!['target'] as int;
    final next = levelMap[level]!['next'] as String;
    final sisa = (target - totalTransaksi).clamp(0, target);
    final progress = (totalTransaksi / target).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Menuju $next',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.8),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            Text(
              'Sisa ${_formatRupiah(sisa)}',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.6),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withOpacity(0.15),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 5,
          ),
        ),
      ],
    );
  }

  // ─── BOTTOM CONTENT AREA ──────────────────────────────────────────────────────
  Widget _buildCreamContent(UserModel? user, String level) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Quick Access'),
        const SizedBox(height: 14),
        // ✅ 1. ROW QUICK ACCESS DIPERBARUI (TAMBAH TOMBOL TOP UP)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TOMBOL BARU: TOP UP
            _quickMenuItem(
              Icons.account_balance_wallet_rounded,
              'Top Up',
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TopUpScreen()),
                ).then((_) {
                  // Refresh halaman setelah top up selesai
                  if (mounted) setState(() {});
                });
              },
            ),
            // TOMBOL LAMA
            _quickMenuItem(
              Icons.local_offer_rounded,
              'Promo',
              () => Navigator.pushNamed(context, '/promo'),
            ),
            _quickMenuItem(
              Icons.people_rounded,
              'Referral',
              () => Navigator.pushNamed(context, '/referral'),
            ),
            _quickMenuItem(
              Icons.flag_rounded,
              'Challenge',
              () => Navigator.pushNamed(context, '/challenge'),
            ),
          ],
        ),

        const SizedBox(height: 28),

        _sectionTitle('Statistik Kamu'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _statCard(
                '${user?.poin ?? 0}',
                'Total Poin',
                Icons.stars_rounded,
                _accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                _formatRupiah(user?.totalTransaksi ?? 0),
                'Total Transaksi',
                Icons.receipt_long_rounded,
                _primaryDark,
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        if (_aiEnabled) ...[
          PersonalizedSectionWidget(user: user!),
          const SizedBox(height: 12),
          SmartRewardSuggestions(user: user!),
          const SizedBox(height: 28),
        ],

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionTitle('Special Promo'),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/promo'),
              child: Text(
                'Lihat Semua',
                style: GoogleFonts.poppins(
                  color: _accent,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _promoCard(
          'Double Point Day',
          'Get 2× points for every purchase',
          Icons.bolt_rounded,
        ),
        const SizedBox(height: 10),
        _promoCard(
          'New Signature Menu',
          '20% off for members',
          Icons.coffee_maker_rounded,
        ),

        const SizedBox(height: 28),

        _sectionTitle('Available Rewards'),
        const SizedBox(height: 14),
        _buildRewardSection(user?.poin ?? 0),
      ],
    );
  }

  // ─── LEVEL PROGRESS ──────────────────────────────────────────────────────────


  // ─── WIDGET HELPERS ──────────────────────────────────────────────────────────
  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.montserrat(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: _primaryDark,
      ),
    );
  }

  // ✅ 2. PARAMETER FUNGSI INI DIUBAH MENJADI VoidCallback AGAR LEBIH FLEKSIBEL
  Widget _quickMenuItem(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: _primaryDark, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _primaryDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: _primaryDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: _textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _promoCard(String title, String subtitle, IconData icon) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/promo'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _primaryDark.withOpacity(0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: _primaryDark, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: _primaryDark,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(color: _textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 12, color: _textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardSection(int poinUser) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('rewards')
          .where('tersedia', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
        }
        final docs = snapshot.data?.docs ?? [];
        final rewards = docs
            .map((d) => RewardModel.fromFirestore(d.data() as Map<String, dynamic>, d.id))
            .where((r) => r.isAktif)
            .toList()
          ..sort((a, b) => a.poinDibutuhkan.compareTo(b.poinDibutuhkan));

        if (rewards.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text('Belum ada reward tersedia', style: TextStyle(color: _textMuted, fontSize: 13)),
            ),
          );
        }

        return Column(
          children: rewards.take(3).map((r) => _rewardCardFromModel(r, poinUser)).toList(),
        );
      },
    );
  }

  Widget _rewardCardFromModel(RewardModel reward, int poinUser) {
    final bool bisa = poinUser >= reward.poinDibutuhkan;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: bisa
            ? Border.all(color: _accent.withOpacity(0.2), width: 1)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (bisa ? _accent : _textMuted).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.redeem_rounded,
              color: bisa ? _accent : _textMuted,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward.nama,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: _primaryDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${reward.poinDibutuhkan} Poin',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                    color: _accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          bisa
              ? CupertinoButton(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  color: _accent,
                  borderRadius: BorderRadius.circular(20),
                  minSize: 0,
                  onPressed: () => _tampilkanKonfirmasiTukar(
                    reward.nama,
                    reward.poinDibutuhkan,
                    poinUser,
                    reward.id,
                  ),
                  child: Text(
                    'Tukar',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                )
              : Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _fieldBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Kurang ${reward.poinDibutuhkan - poinUser}',
                    style: GoogleFonts.poppins(
                      color: _textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

}