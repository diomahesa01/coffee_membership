import 'package:flutter/cupertino.dart'; // Menambahkan Cupertino untuk iOS UI Feel
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String _errorMessage = '';

  // ── Color palette Premium Minimalist White (MATCHED TO LOGIN) ──────────────
  static const Color _bgLight     = Color(0xFFFFFFFF); // Pure White Background
  static const Color _cardBg      = Color(0xFFFFFFFF); // Borderless Premium Card
  static const Color _fieldBg     = Color(0xFFF2F2F7); // iOS Thick System Gray

  static const Color _primaryDark = Color(0xFF04383F); // Teal Gelap untuk teks & elemen utama
  static const Color _accent      = Color(0xFFC9967A); // Rose Gold untuk tombol utama
  static const Color _textMuted   = Color(0xFF8E8E93); // iOS Muted Gray

  // ── Fungsi Proses Registrasi Akun ──────────────────────────────────────────
  Future<void> _register() async {
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || username.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Semua data wajib diisi!';
      });
      return;
    }

    if (username.contains(' ') || username.contains('@')) {
      setState(() {
        _errorMessage = 'Username tidak boleh mengandung spasi atau karakter @!';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final user = await ref.read(authServiceProvider).registerAkun(
        email: email,
        password: password,
        nama: name,
        username: username,
      );

      if (user != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Akun berhasil dibuat! Silakan login.'),
              backgroundColor: Color(0xFF2E7D32),
            ),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back_ios_new_rounded, color: _primaryDark, size: 20),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 10),
              _buildHeader(),
              const SizedBox(height: 24),
              _buildRegisterCard(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          'CREATE ACCOUNT',
          style: GoogleFonts.montserrat(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: _primaryDark,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Join the Think Coffee ritual',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: _textMuted,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withOpacity(0.03), // Soft shadow ultra tipis
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _fieldLabel('FULL NAME'),
            const SizedBox(height: 8),
            _buildCupertinoField(
              controller: _nameController,
              placeholder: 'John Doe',
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: 16),

            _fieldLabel('USERNAME'),
            const SizedBox(height: 8),
            _buildCupertinoField(
              controller: _usernameController,
              placeholder: 'johndoe123',
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 16),

            _fieldLabel('EMAIL ADDRESS'),
            const SizedBox(height: 8),
            _buildCupertinoField(
              controller: _emailController,
              placeholder: 'your@email.com',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),

            _fieldLabel('PASSWORD'),
            const SizedBox(height: 8),
            _buildCupertinoPasswordField(),
            
            // ── Error Message Banner ─────────────────────────────────────────
            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEAEA),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFF3B30).withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Color(0xFFFF3B30), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: GoogleFonts.poppins(
                            color: const Color(0xFFFF3B30),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 28),

            _signUpButton(),
            const SizedBox(height: 24),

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
        color: _primaryDark,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildCupertinoField({
    required TextEditingController controller,
    required String placeholder,
    required IconData icon,
    required TextInputType keyboardType,
  }) {
    return CupertinoTextField(
      controller: controller,
      keyboardType: keyboardType,
      placeholder: placeholder,
      placeholderStyle: GoogleFonts.poppins(
        color: _textMuted.withOpacity(0.5),
        fontSize: 14,
      ),
      style: GoogleFonts.poppins(
        fontSize: 14,
        color: _primaryDark,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      prefix: Padding(
        padding: const EdgeInsets.only(left: 14),
        child: Icon(icon, color: _textMuted, size: 19),
      ),
      decoration: BoxDecoration(
        color: _fieldBg,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildCupertinoPasswordField() {
    return CupertinoTextField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      placeholder: '••••••••',
      placeholderStyle: GoogleFonts.poppins(
        color: _textMuted.withOpacity(0.5),
        fontSize: 14,
      ),
      style: GoogleFonts.poppins(
        fontSize: 14,
        color: _primaryDark,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      prefix: const Padding(
        padding: EdgeInsets.only(left: 14),
        child: Icon(Icons.lock_outline_rounded, color: _textMuted, size: 19),
      ),
      suffix: GestureDetector(
        onTap: () => setState(() => _obscurePassword = !_obscurePassword),
        child: Padding(
          padding: const EdgeInsets.only(right: 14),
          child: Icon(
            _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: _textMuted,
            size: 19,
          ),
        ),
      ),
      decoration: BoxDecoration(
        color: _fieldBg,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _signUpButton() {
    return SizedBox(
      width: double.infinity,
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(vertical: 14),
        color: _accent, // Menggunakan Rose Gold mewah
        borderRadius: BorderRadius.circular(12),
        onPressed: _isLoading ? null : _register,
        child: _isLoading
            ? const CupertinoActivityIndicator(color: Colors.white)
            : Text(
                'Sign Up',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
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
                onTap: () => Navigator.pop(context),
                child: Text(
                  'Sign In',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: _primaryDark,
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