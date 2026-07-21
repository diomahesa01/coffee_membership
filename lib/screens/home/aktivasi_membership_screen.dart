import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ─── Token Warna Utama & Accent ─────────────────────────────────────────────
const _kGreen     = Color(0xFF1B3A2D); // Forest Green Utama
const _kCaramel   = Color(0xFFC9967A); // Rose Gold / Caramel Accent
const _kWhiteBg   = Color(0xFFFFFFFF); // Background Utama Putih Bersih
const _kPaper     = Color(0xFFFFFBF5); // Background Form Card Soft
const _kInk       = Color(0xFF1B3A2D); // Text Utama Dark Forest
const _kMuted     = Color(0xFF9B8E85); // Sub-text Muted Brown

// ─── Token Warna Emas (Gold Gradient Card) ──────────────────────────────────
const _kGoldLight = Color(0xFFE6B875); // Gold Terang
const _kGoldDark  = Color(0xFF9A6E32); // Gold Gelap Premium

// ─── Custom Text Formatter untuk Otomatis Kapital Kode Referral ────────────
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

class AktivasiMembershipScreen extends ConsumerStatefulWidget {
  const AktivasiMembershipScreen({super.key});

  @override
  ConsumerState<AktivasiMembershipScreen> createState() =>
      _AktivasiMembershipScreenState();
}

class _AktivasiMembershipScreenState
    extends ConsumerState<AktivasiMembershipScreen> {
  final _formKey = GlobalKey<FormState>();

  // Text Editing Controllers
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _referralController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Form States
  DateTime? _tanggalLahir;
  bool _tanggalLahirError = false;
  bool _setujuSyarat = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String _errorMessage = '';

  // ─── Function Pilih Tanggal Lahir ──────────────────────────────────────────
  Future<void> _pilihTanggalLahir() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _kGreen,
              onPrimary: Colors.white,
              onSurface: _kInk,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _tanggalLahir = picked;
        _tanggalLahirError = false;
      });
    }
  }

  // ─── Function Process Aktivasi ─────────────────────────────────────────────
  Future<void> _aktivasi() async {
    setState(() => _errorMessage = '');

    // Validasi Tanggal Lahir
    if (_tanggalLahir == null) {
      setState(() => _tanggalLahirError = true);
    } else {
      setState(() => _tanggalLahirError = false);
    }

    // Validasi Form Text Inputs
    final isFormValid = _formKey.currentState!.validate();

    // Validasi Checkbox Syarat & Ketentuan
    if (!_setujuSyarat) {
      setState(() => _errorMessage = 'Anda harus menyetujui Syarat & Ketentuan.');
      return;
    }

    if (!isFormValid || _tanggalLahir == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final authService = ref.read(authServiceProvider);

      // ── LANGKAH 1: Buat akun Firebase Auth + dokumen Firestore dasar ──
      // Diperlukan karena alur sekarang: guest bisa langsung daftar member
      // tanpa login/buat akun terpisah dulu. Username dibuat otomatis dari
      // bagian depan email supaya tidak perlu field tambahan di form.
      final usernameOtomatis =
          _emailController.text.trim().split('@').first.toLowerCase();

      await authService.registerAkun(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        nama: _namaController.text.trim(),
        username: usernameOtomatis,
      );

      // ── LANGKAH 2: Lengkapi data diri & aktifkan status membership ──
      final hasil = await authService.aktivasiMembership(
        nama: _namaController.text.trim(),
        noHp: _noHpController.text.trim(),
        email: _emailController.text.trim(),
        tanggalLahir: _tanggalLahir!,
        kodeReferralDipakai: _referralController.text.trim().toUpperCase(),
      );

      final pakaiReferral = hasil['pakaiReferral'] as bool;
      final totalPoin = hasil['poin'] as int;

      if (!mounted) return;

      // Popup Success Dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: _kWhiteBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: Text(
            '🎉 Resmi Jadi Member!',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              color: _kGreen,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: _kGoldDark,
                size: 64,
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_kGoldLight, _kGoldDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _kGoldDark.withOpacity(0.25),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.stars_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '+$totalPoin Poin',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Welcome Reward',
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (pakaiReferral) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.green.shade100),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.people_alt_rounded,
                        color: Colors.green.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '100 poin welcome + 25 poin bonus referral!',
                          style: GoogleFonts.poppins(
                            color: Colors.green.shade800,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Nikmati semua keuntungan member:\npoin reward, promo eksklusif & lebih banyak lagi!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: _kMuted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: 20,
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, '/home');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Mulai Gunakan! ☕',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      // 1. Print ke terminal/console untuk dilihat oleh developer
      debugPrint('Error Aktivasi: $e');

      // 2. Tampilkan pesan error asli ke pengguna (opsional saat development)
      setState(() => _errorMessage = 'Gagal: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _noHpController.dispose();
    _emailController.dispose();
    _referralController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kWhiteBg,
      appBar: AppBar(
        title: Text(
          'Daftar Membership',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            letterSpacing: 1,
          ),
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
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── BANNER BENEFIT GOLD MEWAH ──────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_kGoldLight, _kGoldDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _kGoldDark.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.card_membership_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Join the Coffee Ritual!',
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _BenefitChip(
                            icon: Icons.stars_rounded,
                            label: '+100 Poin',
                          ),
                          _BenefitChip(
                            icon: Icons.local_offer_rounded,
                            label: 'Eksklusif',
                          ),
                          _BenefitChip(
                            icon: Icons.card_giftcard_rounded,
                            label: 'Reward',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ─── FORM FIELD NAMA LENGKAP ────────────────────────────────
                _buildFieldLabel('Nama Lengkap'),
                TextFormField(
                  controller: _namaController,
                  style: GoogleFonts.poppins(
                    color: _kInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _buildInputDecoration(
                    'Masukkan nama sesuai ID',
                    Icons.person_outline_rounded,
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Nama harus diisi'
                          : null,
                ),

                const SizedBox(height: 20),

                // ─── FORM FIELD NOMOR HP ───────────────────────────────────
                _buildFieldLabel('No. Handphone'),
                TextFormField(
                  controller: _noHpController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: GoogleFonts.poppins(
                    color: _kInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _buildInputDecoration(
                    'Contoh: 08xxxxxxxxxx',
                    Icons.phone_android_rounded,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'No. HP harus diisi';
                    }
                    if (value.trim().length < 10) {
                      return 'Nomor HP minimal 10 digit';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // ─── FORM FIELD EMAIL ────────────────────────────────────────
                _buildFieldLabel('Email'),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.poppins(
                    color: _kInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _buildInputDecoration(
                    'Contoh: nama@email.com',
                    Icons.email_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email harus diisi';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                        .hasMatch(value.trim())) {
                      return 'Format email tidak valid';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // ─── FORM FIELD PASSWORD ────────────────────────────────────
                _buildFieldLabel('Password'),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: GoogleFonts.poppins(
                    color: _kInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _buildInputDecoration(
                    'Minimal 6 karakter',
                    Icons.lock_outline_rounded,
                  ).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        color: _kGreen.withOpacity(0.7),
                        size: 20,
                      ),
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password harus diisi';
                    }
                    if (value.length < 6) {
                      return 'Password minimal 6 karakter';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // ─── FORM FIELD TANGGAL LAHIR ──────────────────────────────
                _buildFieldLabel('Tanggal Lahir'),
                GestureDetector(
                  onTap: _pilihTanggalLahir,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: _kPaper,
                      border: Border.all(
                        color: _tanggalLahirError
                            ? Colors.red.shade300
                            : _kGreen.withOpacity(0.08),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.cake_outlined,
                          color: _tanggalLahirError
                              ? Colors.red.shade400
                              : _kGreen.withOpacity(0.7),
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _tanggalLahir == null
                              ? 'Pilih Tanggal Lahir'
                              : '${_tanggalLahir!.day}/${_tanggalLahir!.month}/${_tanggalLahir!.year}',
                          style: GoogleFonts.poppins(
                            color: _tanggalLahir == null
                                ? (_tanggalLahirError
                                    ? Colors.red.shade400
                                    : _kMuted.withOpacity(0.6))
                                : _kInk,
                            fontSize: 14,
                            fontWeight: _tanggalLahir == null
                                ? FontWeight.w400
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_tanggalLahirError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 12),
                    child: Text(
                      'Tanggal lahir harus dipilih',
                      style: GoogleFonts.poppins(
                        color: Colors.red.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                // ─── FORM FIELD KODE REFERRAL ──────────────────────────────
                _buildFieldLabel('Kode Referral (Opsional)'),
                TextFormField(
                  controller: _referralController,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[a-zA-Z0-9]'),
                    ),
                    UpperCaseTextFormatter(),
                  ],
                  style: GoogleFonts.poppins(
                    color: _kInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _buildInputDecoration(
                    'Contoh: A1B2C3D4',
                    Icons.people_outline_rounded,
                  ).copyWith(
                    helperText: '✨ +25 poin bonus jika pakai kode referral!',
                    helperStyle: GoogleFonts.poppins(
                      color: _kGoldDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ─── CHECKBOX SYARAT & KETENTUAN ───────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: Checkbox(
                        value: _setujuSyarat,
                        activeColor: _kGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        onChanged: (val) {
                          setState(() => _setujuSyarat = val ?? false);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _setujuSyarat = !_setujuSyarat),
                        child: Text(
                          'Saya menyetujui Syarat & Ketentuan Membership',
                          style: GoogleFonts.poppins(
                            color: _kInk,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // ─── ERROR CONTAINER BANNER ─────────────────────────────────
                if (_errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Colors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage,
                              style: GoogleFonts.poppins(
                                color: Colors.red.shade800,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 32),

                // ─── SUBMIT BUTTON ──────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _aktivasi,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 3,
                      shadowColor: _kGreen.withOpacity(0.3),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            'AKTIVASI MEMBERSHIP',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper Builder Label
  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: _kInk,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // Helper Builder Input Decoration
  InputDecoration _buildInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        color: _kMuted.withOpacity(0.6),
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      prefixIcon: Icon(icon, color: _kGreen.withOpacity(0.7), size: 22),
      filled: true,
      fillColor: _kPaper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _kGreen.withOpacity(0.08), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _kGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.red.shade300, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.red.shade600, width: 2),
      ),
      errorStyle: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

// Helper Widget Chip Benefit Banner
class _BenefitChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BenefitChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}