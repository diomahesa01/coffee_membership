import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();

  bool _isLoading = false;
  String _message = '';
  bool _isSuccess = false;

  static const Color _primaryDark = Color(0xFF2C1810);
  static const Color _accent = Color(0xFFC88D5E);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _fieldBg = Color(0xFFF8F4F0);
  static const Color _textMuted = Color(0xFFA0988C);
  static const Color _textDark = Color(0xFF2C1810);
  static const Color _errorRed = Color(0xFFE74C3C);
  static const Color _successGreen = Color(0xFF2E7D32);

  TextStyle _poppins({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = _textDark,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      decoration: TextDecoration.none,
      decorationColor: Colors.transparent,
    );
  }

  Future<void> _handleResetPassword() async {
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _message = 'Silakan masukkan email Anda terlebih dahulu!';
        _isSuccess = false;
      });
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      setState(() {
        _message = 'Format email yang Anda masukkan tidak valid!';
        _isSuccess = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      await ref.read(authServiceProvider).kirimEmailResetPassword(email);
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
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: CupertinoPageScaffold(
        backgroundColor: const Color(0xFFFDF8F3),
        child: SafeArea(
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFDF8F3), Color(0xFFF5E6D3)],
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28.0),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 60),

                            const SizedBox(height: 16),

                            // Header
                            Column(
                              children: [
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [_primaryDark, Color(0xFF4A3520)],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Icon(
                                    Icons.lock_reset_rounded,
                                    color: Color(0xFFD4A574),
                                    size: 32,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Reset Password',
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: _primaryDark,
                                    letterSpacing: 1.5,
                                    height: 1.1,
                                    decoration: TextDecoration.none,
                                    decorationColor: Colors.transparent,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 32),

                            // Card
                            Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: _cardBg,
                                borderRadius: BorderRadius.circular(28),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Lupa Password Anda?',
                                    style: _poppins(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: _primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Masukkan email terdaftar Anda di bawah ini. Kami akan mengirimkan instruksi untuk membuat password baru.',
                                    style: _poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: _textMuted,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 28),

                                  Text(
                                    'EMAIL ADDRESS',
                                    style: _poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _primaryDark.withValues(alpha: 0.7),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: _fieldBg,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: CupertinoTextField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      autocorrect: false,
                                      enableSuggestions: false,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _handleResetPassword(),
                                      placeholder: 'your@email.com',
                                      placeholderStyle: _poppins(
                                        fontSize: 14,
                                        color: _textMuted.withValues(alpha: 0.5),
                                      ),
                                      style: _poppins(fontSize: 14, color: _primaryDark),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                      decoration: const BoxDecoration(),
                                      prefix: const Padding(
                                        padding: EdgeInsets.only(left: 14),
                                        child: Icon(Icons.mail_outline_rounded, color: _textMuted, size: 19),
                                      ),
                                    ),
                                  ),

                                  if (_message.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 18),
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: _isSuccess
                                              ? _successGreen.withValues(alpha: 0.08)
                                              : _errorRed.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              _isSuccess
                                                  ? Icons.check_circle_outline_rounded
                                                  : Icons.error_outline,
                                              color: _isSuccess ? _successGreen : _errorRed,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _message,
                                                style: _poppins(
                                                  color: _isSuccess ? _successGreen : _errorRed,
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

                                  SizedBox(
                                    width: double.infinity,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [_accent, Color(0xFFB57D4A)],
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: CupertinoButton(
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(14),
                                        onPressed: _isLoading ? null : _handleResetPassword,
                                        child: _isLoading
                                            ? const CupertinoActivityIndicator(color: Colors.white)
                                            : Text(
                                                'Kirim Link Reset',
                                                style: _poppins(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),

                                  if (_isSuccess) ...[
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: double.infinity,
                                      child: CupertinoButton(
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        color: _fieldBg,
                                        borderRadius: BorderRadius.circular(14),
                                        onPressed: () {
                                          if (Navigator.canPop(context)) {
                                            Navigator.pop(context);
                                          } else {
                                            Navigator.pushReplacementNamed(context, '/');
                                          }
                                        },
                                        child: Text(
                                          'Kembali ke Halaman Login',
                                          style: _poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: _primaryDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pushReplacementNamed(context, '/');
                      }
                    },
                    child: const Icon(
                      CupertinoIcons.chevron_left,
                      color: _primaryDark,
                      size: 28,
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
}
