import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String _errorMessage = '';

  // ── Color palette ──────────────────────────────────────────
  static const Color _bgDark    = Color(0xFF1B3A2D); // Forest green
  static const Color _accent    = Color(0xFFC9967A); // Rose gold
  static const Color _cream     = Color(0xFFF8F3EA); // Cream white
  static const Color _cardBg    = Color(0xFFFFFBF5); // Card background
  static const Color _fieldBg   = Color(0xFFF0EBE3); // Input field background
  static const Color _textMuted = Color(0xFF9B8E85); // Muted text
  static const Color _border    = Color(0xFFE8E0D8); // Social btn border

  // ── Fungsi Login Email & Password ───────────────────────────
  Future<void> _login() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Email dan Password tidak boleh kosong!';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      print("LOG: Memulai proses autentikasi...");
      final user = await _authService.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        throw 'Koneksi ke server timeout. Silakan coba lagi.';
      });

      if (user != null) {
        print("LOG: Login sukses, UID: ${user.uid}");

        try {
          print("LOG: Menjalankan Notification Service...");
          await NotificationService().setupAfterLogin().timeout(
            const Duration(seconds: 4),
            onTimeout: () => print("LOG: Notification setup timeout, dilompati."),
          );
        } catch (e) {
          print("LOG: Gagal setup notifikasi: $e");
        }

        print("LOG: Mengecek role user ke Firestore...");
        final isAdmin = await _authService.cekIsAdmin(user.uid).timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            print("LOG: Gagal cek status admin (timeout), default ke user biasa.");
            return false;
          },
        );

        if (mounted) {
          if (isAdmin) {
            print("LOG: Navigasi ke Halaman Admin");
            Navigator.pushReplacementNamed(context, '/admin');
          } else {
            print("LOG: Navigasi ke Halaman Home/User");
            Navigator.pushReplacementNamed(context, '/home');
          }
        }
      } else {
        setState(() {
          _errorMessage = 'Akun tidak ditemukan atau gagal autentikasi.';
        });
      }
    } catch (e) {
      print("LOG ERROR UTAMA: $e");
      setState(() {
        if (e is String) {
          _errorMessage = e;
        } else {
          _errorMessage = 'Email atau password salah / kendala jaringan!';
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print("LOG: Proses login selesai, loading dihentikan.");
      }
    }
  }

  // ── FUNGSI BARU: Pemicu Login Google ────────────────────────
  Future<void> _loginDenganGoogle() async {
    print("LOG TOMBOL: Tombol Google berhasil diklik!");

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      print("LOG: Memulai proses Google Sign-In via AuthService...");
      final user = await _authService.loginWithGoogle();

      if (user != null) {
        print("LOG: Google Login sukses, UID: ${user.uid}");

        try {
          print("LOG: Menjalankan Notification Service...");
          await NotificationService().setupAfterLogin().timeout(
            const Duration(seconds: 4),
            onTimeout: () => print("LOG: Notification setup timeout, dilompati."),
          );
        } catch (e) {
          print("LOG: Gagal setup notifikasi setelah Google Login: $e");
        }

        print("LOG: Mengecek role user ke Firestore...");
        final isAdmin = await _authService.cekIsAdmin(user.uid).timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            print("LOG: Gagal cek status admin (timeout), default ke user biasa.");
            return false;
          },
        );

        if (mounted) {
          if (isAdmin) {
            print("LOG: Navigasi ke Halaman Admin");
            Navigator.pushReplacementNamed(context, '/admin');
          } else {
            print("LOG: Navigasi ke Halaman Home/User");
            Navigator.pushReplacementNamed(context, '/home');
          }
        }
      } else {
        print("LOG: Proses Google Sign-In dibatalkan oleh pengguna.");
      }
    } catch (e) {
      print("LOG ERROR GOOGLE: $e");
      setState(() {
        _errorMessage = 'Gagal masuk dengan Google. Pastikan jaringan aman atau konfigurasi SHA-1 tepat.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print("LOG: Proses Google Sign-In selesai.");
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 52),
                  _buildHeader(),
                  const SizedBox(height: 36),
                  _buildLoginCard(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return SizedBox.expand(
      child: Stack(
        children: [
          Container(color: _bgDark),
          Positioned(
            top: -50,
            right: -50,
            child: _circle(190, 0.13),
          ),
          Positioned(
            top: 120,
            right: 28,
            child: _circle(65, 0.08),
          ),
          Positioned(
            top: 300,
            left: -25,
            child: _circle(130, 0.06),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _accent.withOpacity(opacity),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            color: _accent.withOpacity(0.15),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _accent.withOpacity(0.3), width: 1.5),
          ),
          child: const Icon(Icons.coffee, color: _accent, size: 30),
        ),
        const SizedBox(height: 16),
        Text(
          'THINK COFFEE',
          style: GoogleFonts.montserrat(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: _cream,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'YOUR DAILY COFFEE RITUAL',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _cream.withOpacity(0.4),
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.22),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Text(
                    'Welcome back',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: _bgDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in to continue shopping',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13, 
                      fontWeight: FontWeight.w500,
                      color: _textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            _fieldLabel('EMAIL'),
            const SizedBox(height: 8),
            _textField(
              controller: _emailController,
              hint: 'your@email.com',
              icon: Icons.mail_outline_rounded,
            ),
            const SizedBox(height: 18),

            _fieldLabel('PASSWORD'),
            const SizedBox(height: 8),
            _passwordField(),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/forgot-password');
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Forgot password?',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: _accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: GoogleFonts.poppins(
                            color: Colors.red, 
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            _signInButton(),
            const SizedBox(height: 24),

            _orDivider(),
            const SizedBox(height: 18),

            _socialButtons(),
            const SizedBox(height: 26),

            _registerLink(),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: _bgDark,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _fieldBg,
        borderRadius: BorderRadius.circular(13),
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.emailAddress,
        style: GoogleFonts.poppins(fontSize: 14, color: _bgDark, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            color: _textMuted.withOpacity(0.55),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(icon, color: _textMuted, size: 19),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
      ),
    );
  }

  Widget _passwordField() {
    return Container(
      decoration: BoxDecoration(
        color: _fieldBg,
        borderRadius: BorderRadius.circular(13),
      ),
      child: TextField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        style: GoogleFonts.poppins(fontSize: 14, color: _bgDark, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: '••••••••',
          hintStyle: GoogleFonts.poppins(
            color: _textMuted.withOpacity(0.55),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: const Icon(Icons.lock_outline_rounded, color: _textMuted, size: 19),
          suffixIcon: GestureDetector(
            onTap: () => setState(() => _obscurePassword = !_obscurePassword),
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: _textMuted,
                size: 19,
              ),
            ),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
      ),
    );
  }

  Widget _signInButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _login,
        style: ElevatedButton.styleFrom(
          backgroundColor: _bgDark,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text(
                'Sign In',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }

  Widget _orDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: _textMuted.withOpacity(0.25), thickness: 0.5)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'or continue with',
            style: GoogleFonts.poppins(fontSize: 11, color: _textMuted, fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(child: Divider(color: _textMuted.withOpacity(0.25), thickness: 0.5)),
      ],
    );
  }

  Widget _socialButtons() {
    return SizedBox(
      width: double.infinity,
      child: _socialBtn(
        'Google', 
        Icons.g_mobiledata, 
        const Color(0xFFDB4437),
        onTap: _loginDenganGoogle,
      ),
    );
  }

  // Update tanda terima fungsi callback onTap
  Widget _socialBtn(String label, IconData icon, Color iconColor, {required VoidCallback onTap}) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : onTap, // Menjalankan callback jika tidak sedang loading
          borderRadius: BorderRadius.circular(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: _bgDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _registerLink() {
    return Center(
      child: RichText(
        text: TextSpan(
          text: "Don't have an account? ",
          style: GoogleFonts.poppins(fontSize: 13, color: _textMuted, fontWeight: FontWeight.w500),
          children: [
            WidgetSpan(
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/register'),
                child: Text(
                  'Sign Up',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: _bgDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}