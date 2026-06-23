import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String _message = '';
  bool _isSuccess = false;

  // ── Color palette (Sesuai dengan LoginScreen) ──────────────
  static const Color _bgDark    = Color(0xFF1B3A2D); // Forest green
  static const Color _accent    = Color(0xFFC9967A); // Rose gold
  static const Color _cream     = Color(0xFFF8F3EA); // Cream white
  static const Color _cardBg    = Color(0xFFFFFBF5); // Card background
  static const Color _fieldBg   = Color(0xFFF0EBE3); // Input field background
  static const Color _textMuted = Color(0xFF9B8E85); // Muted text

  Future<void> _handleResetPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _message = 'Silakan masukkan email Anda terlebih dahulu!';
        _isSuccess = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      await _authService.kirimEmailResetPassword(email);
      setState(() {
        _isSuccess = true;
        _message = 'Link reset password telah dikirim ke email Anda. Silakan periksa kotak masuk atau folder spam.';
      });
      _emailController.clear();
    } catch (e) {
      setState(() {
        _isSuccess = false;
        if (e.toString().contains('user-not-found')) {
          _message = 'Email tidak terdaftar di sistem kami.';
        } else if (e.toString().contains('invalid-email')) {
          _message = 'Format email yang Anda masukkan salah.';
        } else {
          _message = 'Terjadi kesalahan. Silakan coba beberapa saat lagi.';
        }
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
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _cream, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Header Mini
              Column(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.lock_reset_rounded, color: _accent, size: 26),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Reset Password',
                    style: GoogleFonts.montserrat(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: _cream,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),

              // Main Card
              Container(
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
                      Text(
                        'Lupa Password Anda?',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _bgDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Masukkan email terdaftar Anda di bawah ini. Kami akan mengirimkan instruksi untuk membuat password baru.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _textMuted,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Input Field
                      Text(
                        'EMAIL',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: _bgDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: _fieldBg,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: GoogleFonts.poppins(fontSize: 14, color: _bgDark, fontWeight: FontWeight.w500),
                          decoration: InputDecoration(
                            hintText: 'your@email.com',
                            hintStyle: GoogleFonts.poppins(
                              color: _textMuted.withOpacity(0.55),
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(Icons.mail_outline_rounded, color: _textMuted, size: 19),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                          ),
                        ),
                      ),

                      // Status/Error Message
                      if (_message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 18),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _isSuccess ? Colors.green.shade50 : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _isSuccess ? Colors.green.shade200 : Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _isSuccess ? Icons.check_circle_outline_rounded : Icons.error_outline,
                                  color: _isSuccess ? Colors.green : Colors.red,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _message,
                                    style: GoogleFonts.poppins(
                                      color: _isSuccess ? Colors.green.shade900 : Colors.red,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleResetPassword,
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
                                  'Kirim Link Reset',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}