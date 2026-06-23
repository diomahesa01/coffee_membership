import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String _errorMessage = '';

  // ── Color palette (Disamakan persis dengan LoginScreen) ──
  static const Color _bgDark    = Color(0xFF1B3A2D); // Forest green
  static const Color _accent    = Color(0xFFC9967A); // Rose gold
  static const Color _cream     = Color(0xFFF8F3EA); // Cream white
  static const Color _cardBg    = Color(0xFFFFFBF5); // Card background
  static const Color _fieldBg   = Color(0xFFF0EBE3); // Input field background
  static const Color _textMuted = Color(0xFF9B8E85); // Muted text

  Future<void> _register() async {
    final nama = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (nama.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Semua data wajib diisi!';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      print("LOG: Memulai proses registrasi akun...");
      final user = await _authService.registerAkun(
        email: email,
        password: password,
        nama: nama,
      );

      if (user != null) {
        print("LOG: Registrasi sukses, UID: ${user.uid}. Mengarahkan ke Home.");
        if (mounted) {
          // Setelah berhasil daftar, langsung arahkan ke halaman home/user
          Navigator.pushReplacementNamed(context, '/home');
        }
      }
    } catch (e) {
      print("LOG ERROR REGISTER: $e");
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print("LOG: Proses registrasi selesai.");
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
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
                  const SizedBox(height: 40),
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildRegisterCard(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Elemen Lingkaran Latar Belakang ──────────────────────────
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
            top: 450,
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

  // ── Brand Header ────────────────────────────────────────────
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
          'START YOUR REWARD JOURNEY',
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

  // ── Main Register Card ──────────────────────────────────────
  Widget _buildRegisterCard() {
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
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: _bgDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign up to get 100 welcome points',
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
            const SizedBox(height: 24),

            // Field Nama Lengkap
            _fieldLabel('FULL NAME'),
            const SizedBox(height: 8),
            _textField(
              controller: _nameController,
              hint: 'John Doe',
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: 16),

            // Field Email
            _fieldLabel('EMAIL'),
            const SizedBox(height: 8),
            _textField(
              controller: _emailController,
              hint: 'your@email.com',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),

            // Field Password
            _fieldLabel('PASSWORD'),
            const SizedBox(height: 8),
            _passwordField(),
            const SizedBox(height: 8),

            // Baris Pesan Error
            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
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
            const SizedBox(height: 20),

            // Tombol Sign Up
            _signUpButton(),
            const SizedBox(height: 24),

            // Link Kembali ke Login
            _loginLink(),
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
    required TextInputType keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _fieldBg,
        borderRadius: BorderRadius.circular(13),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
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

  Widget _signUpButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _register,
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
                'Sign Up',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }

  Widget _loginLink() {
    return Center(
      child: RichText(
        text: TextSpan(
          text: "Already have an account? ",
          style: GoogleFonts.poppins(fontSize: 13, color: _textMuted, fontWeight: FontWeight.w500),
          children: [
            WidgetSpan(
              child: GestureDetector(
                onTap: () => Navigator.pop(context), // Kembali ke halaman Login
                child: Text(
                  'Sign In',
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