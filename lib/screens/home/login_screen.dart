import 'dart:math' show pi;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String _errorMessage = '';

  static const Color _primaryDark = Color(0xFF2C1810);
  static const Color _accent = Color(0xFFC88D5E);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _fieldBg = Color(0xFFF8F4F0);
  static const Color _textMuted = Color(0xFFA0988C);
  static const Color _textDark = Color(0xFF2C1810);
  static const Color _errorRed = Color(0xFFE74C3C);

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

  TextStyle _playfair({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = _textDark,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      decoration: TextDecoration.none,
      decorationColor: Colors.transparent,
    );
  }

  Future<void> _handlePostLogin(dynamic user) async {
    if (kDebugMode) print("LOG: Login sukses, UID: ${user.uid}");

    try {
      if (kDebugMode) print("LOG: Menjalankan Notification Service...");
      await ref.read(notificationServiceProvider).setupAfterLogin().timeout(
        const Duration(seconds: 4),
        onTimeout: () {
          if (kDebugMode) print("LOG: Notification setup timeout, dilompati.");
        },
      );
    } catch (e) {
      if (kDebugMode) print("LOG: Gagal setup notifikasi: $e");
    }

    if (kDebugMode) print("LOG: Mengecek role user ke Firestore...");
    final role = await ref.read(authServiceProvider)
        .dapatkanRoleUser(user.uid)
        .timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            if (kDebugMode) {
              print("LOG: Gagal cek status role (timeout), default ke member.");
            }
            return 'member';
          },
        );

    if (!mounted) return;

    if (role == 'admin') {
      if (kDebugMode) print("LOG: Navigasi ke Halaman Admin");
      Navigator.pushNamedAndRemoveUntil(context, '/admin', (route) => false);
    } else if (role == 'kasir') {
      if (kDebugMode) print("LOG: Navigasi ke Halaman Kasir");
      Navigator.pushNamedAndRemoveUntil(context, '/kasir', (route) => false);
    } else {
      if (kDebugMode) print("LOG: Navigasi ke Halaman Home/User");
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    }
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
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
      if (kDebugMode) print("LOG: Memulai proses autentikasi...");
      final user = await ref.read(authServiceProvider)
          .login(
            _emailController.text.trim(),
            _passwordController.text.trim(),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw 'Koneksi ke server timeout. Silakan coba lagi.';
            },
          );

      if (user != null) {
        await _handlePostLogin(user);
      } else {
        setState(() {
          _errorMessage = 'Akun tidak ditemukan atau gagal autentikasi.';
        });
      }
    } catch (e) {
      if (kDebugMode) print("LOG ERROR UTAMA: $e");
      setState(() {
        if (e is String) {
          _errorMessage = e;
        } else {
          _errorMessage =
              'Email atau password salah / kendala jaringan!';
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        if (kDebugMode) print("LOG: Proses login selesai, loading dihentikan.");
      }
    }
  }

  Future<void> _loginDenganApple() async {
    FocusScope.of(context).unfocus();

    if (kDebugMode) print("LOG TOMBOL: Tombol Apple berhasil diklik!");

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      if (kDebugMode) print("LOG: Memulai proses Apple Sign-In via AuthService...");
      final user = await ref.read(authServiceProvider).loginWithApple();

      if (user != null) {
        await _handlePostLogin(user);
      } else {
        if (kDebugMode) {
          print("LOG: Proses Apple Sign-In dibatalkan oleh pengguna.");
        }
      }
    } catch (e) {
      if (kDebugMode) print("LOG ERROR APPLE: $e");
      setState(() {
        _errorMessage = 'Gagal masuk dengan Apple. Pastikan perangkat mendukung Apple Sign In.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        if (kDebugMode) print("LOG: Proses Apple Sign-In selesai.");
      }
    }
  }

  Future<void> _loginDenganGoogle() async {
    FocusScope.of(context).unfocus();

    if (kDebugMode) print("LOG TOMBOL: Tombol Google berhasil diklik!");

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      if (kDebugMode) print("LOG: Memulai proses Google Sign-In via AuthService...");
      final user = await ref.read(authServiceProvider).loginWithGoogle();

      if (user != null) {
        await _handlePostLogin(user);
      } else {
        if (kDebugMode) {
          print("LOG: Proses Google Sign-In dibatalkan oleh pengguna.");
        }
      }
    } catch (e) {
      if (kDebugMode) print("LOG ERROR GOOGLE: $e");
      setState(() {
        _errorMessage = 'Gagal masuk dengan Google. Pastikan jaringan aman.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        if (kDebugMode) print("LOG: Proses Google Sign-In selesai.");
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
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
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
                                _buildHeader(),
                                const SizedBox(height: 36),
                                _buildLoginCard(),
                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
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
                        Navigator.pushReplacementNamed(context, '/guest');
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

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_primaryDark, Color(0xFF4A3520)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.coffee,
            color: Color(0xFFD4A574),
            size: 36,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'THINK COFFEE',
          style: _playfair(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            color: _primaryDark,
            letterSpacing: 2.5,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'YOUR DAILY COFFEE RITUAL',
          style: _poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: _textMuted,
            letterSpacing: 3.5,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WELCOME',
            style: _poppins(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: _primaryDark,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Sign in to continue your journey',
            style: _poppins(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 32),

          _fieldLabel('EMAIL ADDRESS'),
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
              textInputAction: TextInputAction.next,
              placeholder: 'your@email.com',
              placeholderStyle: _poppins(
                fontSize: 14,
                color: _textMuted.withValues(alpha: 0.5),
              ),
              style: _poppins(fontSize: 14, color: _primaryDark),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(),
            ),
          ),
          const SizedBox(height: 20),

          _fieldLabel('PASSWORD'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: _fieldBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: CupertinoTextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _login(),
              placeholder: '••••••••',
              placeholderStyle: _poppins(
                fontSize: 14,
                color: _textMuted.withValues(alpha: 0.6),
              ),
              style: _poppins(fontSize: 14, color: _primaryDark),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(),
              suffix: CupertinoButton(
                padding: const EdgeInsets.only(right: 12),
                minimumSize: Size.zero,
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                child: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: _textMuted,
                  size: 18,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
              child: Text(
                'Forgot password?',
                style: _poppins(
                  fontSize: 12.5,
                  color: _accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          if (_errorMessage.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _errorRed.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: _errorRed,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage,
                      style: _poppins(
                        color: _errorRed,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          _signInButton(),
          const SizedBox(height: 18),

          _orDivider(),
          const SizedBox(height: 18),

          _socialButton(
            icon: SizedBox(
              width: 22,
              height: 22,
              child: Stack(
                children: [
                  CustomPaint(
                    size: const Size(22, 22),
                    painter: _GoogleCirclePainter(),
                  ),
                  Center(
                    child: Text(
                      'G',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        decoration: TextDecoration.none,
                        decorationColor: Colors.transparent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            label: 'Continue with Google',
            textColor: _textDark,
            bgColor: Colors.white,
            onPressed: _isLoading ? null : _loginDenganGoogle,
          ),
          const SizedBox(height: 12),

          _socialButton(
            icon: SizedBox(
              width: 22,
              height: 22,
              child: CustomPaint(
                painter: _AppleIconCleanPainter(),
              ),
            ),
            label: 'Continue with Apple',
            textColor: Colors.white,
            bgColor: const Color(0xFF000000),
            onPressed: _isLoading ? null : _loginDenganApple,
          ),
          const SizedBox(height: 16),

          _buildDaftarMembership(),
        ],
      ),
    );
  }

  Widget _buildDaftarMembership() {
    return Center(
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        minimumSize: Size.zero,
        onPressed: () => Navigator.pushNamed(context, '/aktivasi-membership'),
        child: Text.rich(
          TextSpan(
            style: _poppins(fontSize: 13, color: _textMuted),
            children: [
              TextSpan(text: "Don't have an account? "),
              TextSpan(
                text: 'Daftar Membership',
                style: _poppins(
                  fontWeight: FontWeight.w700,
                  color: _accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: _poppins(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _primaryDark.withValues(alpha: 0.7),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _signInButton() {
    return SizedBox(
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
          onPressed: _isLoading ? null : _login,
          child: _isLoading
              ? const CupertinoActivityIndicator(color: Colors.white)
              : Text(
                  'Sign In',
                  style: _poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _orDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(height: 1, color: _textMuted.withValues(alpha: 0.15)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'or continue with',
            style: _poppins(
              fontSize: 11,
              color: _textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Container(height: 1, color: _textMuted.withValues(alpha: 0.15)),
        ),
      ],
    );
  }

  Widget _socialButton({
    required Widget icon,
    required String label,
    required Color textColor,
    required Color bgColor,
    VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: bgColor == Colors.white
              ? Border.all(color: _textMuted.withValues(alpha: 0.15), width: 1)
              : null,
        ),
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(vertical: 12),
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          pressedOpacity: 0.85,
          onPressed: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: 10),
              Text(
                label,
                style: _poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoogleCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final half = s / 2;

    void drawSegment(Color color, double start, double sweep) {
      final p = Paint()..color = color;
      canvas.drawArc(Offset.zero & size, start, sweep, true, p);
    }

    drawSegment(const Color(0xFF4285F4), -pi, pi / 2);
    drawSegment(const Color(0xFFEA4335), -pi / 2, pi / 2);
    drawSegment(const Color(0xFFFBBC05), 0, pi / 2);
    drawSegment(const Color(0xFF34A853), pi / 2, pi / 2);

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final gapW = s * 0.13;
    final gapH = s * 0.30;

    canvas.drawCircle(Offset(half, half), half * 0.35, paint);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(half + half * 0.5, half),
        width: gapW,
        height: gapH,
      ),
      paint,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(half - half * 0.40, half),
        width: half * 0.55,
        height: gapH * 0.65,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AppleIconCleanPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final path = Path();

    path.moveTo(w * 0.500, h * 0.190);
    path.cubicTo(w * 0.480, h * 0.190, w * 0.460, h * 0.195, w * 0.440, h * 0.205);
    path.cubicTo(w * 0.420, h * 0.215, w * 0.405, h * 0.225, w * 0.395, h * 0.235);
    path.cubicTo(w * 0.385, h * 0.245, w * 0.375, h * 0.255, w * 0.365, h * 0.265);
    path.cubicTo(w * 0.345, h * 0.290, w * 0.330, h * 0.315, w * 0.320, h * 0.340);
    path.cubicTo(w * 0.310, h * 0.365, w * 0.305, h * 0.390, w * 0.305, h * 0.415);
    path.cubicTo(w * 0.305, h * 0.440, w * 0.310, h * 0.465, w * 0.320, h * 0.490);
    path.cubicTo(w * 0.330, h * 0.515, w * 0.340, h * 0.535, w * 0.350, h * 0.550);
    path.cubicTo(w * 0.360, h * 0.565, w * 0.370, h * 0.580, w * 0.380, h * 0.595);
    path.cubicTo(w * 0.390, h * 0.610, w * 0.398, h * 0.622, w * 0.405, h * 0.632);
    path.cubicTo(w * 0.412, h * 0.642, w * 0.420, h * 0.655, w * 0.428, h * 0.670);
    path.cubicTo(w * 0.436, h * 0.685, w * 0.442, h * 0.698, w * 0.446, h * 0.710);
    path.cubicTo(w * 0.450, h * 0.722, w * 0.456, h * 0.738, w * 0.464, h * 0.758);
    path.cubicTo(w * 0.472, h * 0.778, w * 0.478, h * 0.792, w * 0.482, h * 0.800);
    path.cubicTo(w * 0.486, h * 0.808, w * 0.492, h * 0.820, w * 0.500, h * 0.835);

    path.cubicTo(w * 0.508, h * 0.820, w * 0.514, h * 0.808, w * 0.518, h * 0.800);
    path.cubicTo(w * 0.522, h * 0.792, w * 0.528, h * 0.778, w * 0.536, h * 0.758);
    path.cubicTo(w * 0.544, h * 0.738, w * 0.550, h * 0.722, w * 0.554, h * 0.710);
    path.cubicTo(w * 0.558, h * 0.698, w * 0.564, h * 0.685, w * 0.572, h * 0.670);
    path.cubicTo(w * 0.580, h * 0.655, w * 0.588, h * 0.642, w * 0.595, h * 0.632);
    path.cubicTo(w * 0.602, h * 0.622, w * 0.610, h * 0.610, w * 0.620, h * 0.595);
    path.cubicTo(w * 0.630, h * 0.580, w * 0.640, h * 0.565, w * 0.650, h * 0.550);
    path.cubicTo(w * 0.660, h * 0.535, w * 0.670, h * 0.515, w * 0.680, h * 0.490);
    path.cubicTo(w * 0.690, h * 0.465, w * 0.695, h * 0.440, w * 0.695, h * 0.415);
    path.cubicTo(w * 0.695, h * 0.390, w * 0.690, h * 0.365, w * 0.680, h * 0.340);
    path.cubicTo(w * 0.670, h * 0.315, w * 0.655, h * 0.290, w * 0.635, h * 0.265);
    path.cubicTo(w * 0.625, h * 0.255, w * 0.615, h * 0.245, w * 0.605, h * 0.235);
    path.cubicTo(w * 0.595, h * 0.225, w * 0.580, h * 0.215, w * 0.560, h * 0.205);
    path.cubicTo(w * 0.540, h * 0.195, w * 0.520, h * 0.190, w * 0.500, h * 0.190);

    path.close();
    canvas.drawPath(path, paint);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.500, h * 0.120),
        width: w * 0.12,
        height: h * 0.09,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
