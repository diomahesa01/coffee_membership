import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';

// ─── Token Warna Premium (Diselaraskan dengan Tema Utama Aplikasi) ───
const _kGreen      = Color(0xFF1B3A2D); // Forest green utama
const _kWhiteBg    = Color(0xFFFFFFFF); // Latar belakang putih bersih
const _kPaper      = Color(0xFFFFFBF5); // Latar belakang kartu/form soft
const _kInk        = Color(0xFF1B3A2D); // Text utama gelap
const _kMuted      = Color(0xFF9B8E85); // Muted text brown-grey
const _kGoldLight  = Color(0xFFE6B875); // Emas terang premium
const _kGoldDark   = Color(0xFF9A6E32); // Emas gelap elegan

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();

  bool _isLoading = false;
  bool _isEditMode = false;
  bool _isDataLoaded = false;

  Future<void> _simpanProfil() async {
    if (_namaController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Nama tidak boleh kosong', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(userServiceProvider).updateProfile(
        nama: _namaController.text.trim(),
        noHp: _noHpController.text.trim(),
      );

      setState(() => _isEditMode = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profil berhasil diperbarui! ✅', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            backgroundColor: _kGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui profil', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _kPaper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text('Logout', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: _kInk)),
        content: Text('Yakin ingin keluar dari akun kamu?', style: GoogleFonts.poppins(color: _kMuted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: GoogleFonts.poppins(color: _kMuted, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Logout', style: GoogleFonts.poppins(color: Colors.red, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await ref.read(authServiceProvider).logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _noHpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kWhiteBg,
      appBar: AppBar(
        title: Text(
          'Profil Saya',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _kGreen,
        actions: [
          if (!_isEditMode)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                icon: const Icon(Icons.mode_edit_outline_rounded, size: 22),
                onPressed: () => setState(() => _isEditMode = true),
              ),
            ),
        ],
      ),
      body: ref.watch(currentUserStreamProvider).when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: _kGreen),
        ),
        error: (err, stack) => Center(
          child: Text('Data tidak ditemukan', style: GoogleFonts.poppins(color: _kMuted)),
        ),
        data: (user) {
          if (user == null) {
            return Center(child: Text('Data tidak ditemukan', style: GoogleFonts.poppins(color: _kMuted)));
          }

          if (!_isDataLoaded) {
            _namaController.text = user.nama;
            _noHpController.text = user.noHp;
            _isDataLoaded = true;
          }

          final tanggalLahirStr = user.tanggalLahir != null
              ? '${user.tanggalLahir!.day}/${user.tanggalLahir!.month}/${user.tanggalLahir!.year}'
              : 'Belum diisi';

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ─── FOTO PROFIL & STATUS MEMBER ────────────────────────────
                Center(
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: _kGoldLight, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: _kGreen.withOpacity(0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            )
                          ]
                        ),
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: _kGreen,
                          child: Text(
                            user.nama.isNotEmpty ? user.nama[0].toUpperCase() : 'M',
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 38,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Badge Status Member
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: user.isMember ? _kGreen.withOpacity(0.06) : Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: user.isMember ? _kGreen.withOpacity(0.1) : Colors.orange.shade200,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              user.isMember ? Icons.workspace_premium_rounded : Icons.person_outline_rounded,
                              color: user.isMember ? _kGreen : Colors.orange.shade800,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              user.isMember ? '${user.level} Member' : 'Non Member',
                              style: GoogleFonts.poppins(
                                color: user.isMember ? _kGreen : Colors.orange.shade800,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Banner Aktivasi Membership (Jika Belum Member)
                if (!user.isMember) ...[
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/aktivasi-membership'),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF9E6),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _kGoldLight.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.card_membership_rounded, color: _kGoldDark),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Aktifkan membership untuk dapatkan poin & reward menarik!',
                              style: GoogleFonts.poppins(
                                  color: _kGoldDark,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_ios_rounded, color: _kGoldDark, size: 14),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // ─── INFORMASI PRIBADI ──────────────────────────────────────
                Text(
                  'Informasi Pribadi',
                  style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w800, color: _kInk),
                ),
                const SizedBox(height: 14),

                _fieldProfil(
                  label: 'Nama Lengkap',
                  controller: _namaController,
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 14),

                // No HP Hanya Tampil Jika Sudah Member
                if (user.isMember) ...[
                  _fieldProfil(
                    label: 'No. HP',
                    controller: _noHpController,
                    icon: Icons.phone_android_rounded,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                ],

                _infoTampilan(
                  label: 'Email',
                  value: user.email,
                  icon: Icons.mail_outline_rounded,
                ),
                const SizedBox(height: 14),

                _infoTampilan(
                  label: 'Tanggal Lahir',
                  value: tanggalLahirStr,
                  icon: Icons.cake_outlined,
                ),

                const SizedBox(height: 32),

                // ─── STATISTIK MEMBER (Hanya Tampil Jika Sudah Member) ──────
                if (user.isMember) ...[
                  Text(
                    'Statistik Member',
                    style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w800, color: _kInk),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _statKecil('${user.poin}', 'Poin', Icons.stars_rounded, _kGoldDark),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statKecil('${user.totalReferral}', 'Referral', Icons.group_add_rounded, const Color(0xFF2E6B9E)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statKecil(
                          user.kodeReferral.isNotEmpty ? user.kodeReferral : '-',
                          'Kode',
                          Icons.qr_code_2_rounded,
                          _kGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),

                  // ─── FITUR PHASE 2 ─────────────────────────────────────────
                  Text(
                    'Fitur',
                    style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w800, color: _kInk),
                  ),
                  const SizedBox(height: 14),
                  _menuFitur(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Dompet Digital',
                    onTap: () => Navigator.pushNamed(context, '/wallet'),
                  ),
                  _menuFitur(
                    icon: Icons.local_offer_rounded,
                    label: 'Kupon Saya',
                    onTap: () => Navigator.pushNamed(context, '/coupons'),
                  ),
                  _menuFitur(
                    icon: Icons.coffee_rounded,
                    label: 'Kartu Stamp',
                    onTap: () => Navigator.pushNamed(context, '/stamp-card'),
                  ),
                  _menuFitur(
                    icon: Icons.emoji_events_rounded,
                    label: 'Level Membership',
                    onTap: () => Navigator.pushNamed(context, '/loyalty-levels'),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Engagement',
                    style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w800, color: _kInk),
                  ),
                  const SizedBox(height: 14),
                  _menuFitur(
                    icon: Icons.flag_rounded,
                    label: 'Challenge & Mission',
                    onTap: () => Navigator.pushNamed(context, '/challenge'),
                  ),
                  _menuFitur(
                    icon: Icons.emoji_events_rounded,
                    label: 'Pencapaian',
                    onTap: () => Navigator.pushNamed(context, '/achievements'),
                  ),
                  _menuFitur(
                    icon: Icons.trending_up_rounded,
                    label: 'Progres & XP',
                    onTap: () => Navigator.pushNamed(context, '/gamification'),
                  ),
                  _menuFitur(
                    icon: Icons.map_rounded,
                    label: 'Coffee Passport',
                    onTap: () => Navigator.pushNamed(context, '/passport'),
                  ),
                  _menuFitur(
                    icon: Icons.card_membership_rounded,
                    label: 'Langganan',
                    onTap: () => Navigator.pushNamed(context, '/subscriptions'),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'AI & Intelligence',
                    style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w800, color: _kInk),
                  ),
                  const SizedBox(height: 14),
                  _menuFitur(
                    icon: Icons.auto_awesome_rounded,
                    label: 'AI Insights',
                    onTap: () => Navigator.pushNamed(context, '/ai-insights'),
                  ),
                  _menuFitur(
                    icon: Icons.campaign_rounded,
                    label: 'Smart Campaign',
                    onTap: () => Navigator.pushNamed(context, '/smart-campaign'),
                  ),
                  _menuFitur(
                    icon: Icons.trending_up_rounded,
                    label: 'Predictive Analytics',
                    onTap: () => Navigator.pushNamed(context, '/predictive-analytics'),
                  ),
                  const SizedBox(height: 36),
                ],

                // ─── AKSI TOMBOL (EDIT MODE & LOGOUT) ────────────────────────
                if (_isEditMode)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _isEditMode = false;
                              _namaController.text = user.nama;
                              _noHpController.text = user.noHp;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: _kGreen.withOpacity(0.2)),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text('Batal', style: GoogleFonts.poppins(color: _kMuted, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _simpanProfil,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _kGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 2,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                )
                              : Text('Simpan', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.5)),
                        ),
                      ),
                    ],
                  ),

                if (!_isEditMode)
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout_rounded, color: Colors.red, size: 18),
                      label: Text('LOGOUT AKUN', style: GoogleFonts.montserrat(color: Colors.red, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _fieldProfil({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      enabled: _isEditMode,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(color: _kInk, fontSize: 14, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: _kMuted, fontSize: 13, fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, color: _isEditMode ? _kGreen : _kMuted.withOpacity(0.7), size: 20),
        filled: true,
        fillColor: _isEditMode ? Colors.white : _kGreen.withOpacity(0.03),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _kGreen.withOpacity(0.08), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _kGreen, width: 2),
        ),
      ),
    );
  }

  Widget _infoTampilan({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: _kGreen.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kGreen.withOpacity(0.04), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: _kMuted.withOpacity(0.7), size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.poppins(color: _kMuted, fontSize: 11, fontWeight: FontWeight.w500)),
                const SizedBox(height: 1),
                Text(value, style: GoogleFonts.poppins(color: _kInk, fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuFitur({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: _kGreen.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kGreen.withOpacity(0.06), width: 1),
      ),
      child: ListTile(
        leading: Icon(icon, color: _kGreen, size: 24),
        title: Text(label, style: GoogleFonts.poppins(color: _kInk, fontSize: 14, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, color: _kMuted),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _statKecil(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: _kPaper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kGreen.withOpacity(0.06), width: 1.5),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14, color: _kInk),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: GoogleFonts.poppins(color: _kMuted, fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
