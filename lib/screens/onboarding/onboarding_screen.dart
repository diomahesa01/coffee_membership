import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const Color _primaryDark = Color(0xFF2C1810);
  static const Color _accent = Color(0xFFC88D5E);
  static const Color _bgStart = Color(0xFFFDF8F3);
  static const Color _bgEnd = Color(0xFFF5E6D3);
  static const Color _textMuted = Color(0xFFA0988C);

  TextStyle _poppins({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = _primaryDark,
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

  final List<Map<String, dynamic>> _onboardingData = [
    {
      'icon': Icons.coffee,
      'iconColor': Color(0xFFD4A574),
      'title': 'Crafted to Perfection',
      'subtitle': 'Nikmati kemudahan memesan kopi favorit Anda dengan standar kualitas premium terbaik.',
    },
    {
      'icon': Icons.stars_rounded,
      'iconColor': Color(0xFFD4A574),
      'title': 'Earn Exclusive Points',
      'subtitle': 'Kumpulkan poin di setiap transaksi dan tingkatkan membership tier Anda untuk keuntungan melimpah.',
    },
    {
      'icon': Icons.card_membership_rounded,
      'iconColor': Color(0xFFD4A574),
      'title': 'Join the Community',
      'subtitle': 'Tukarkan poin Anda dengan merchandise eksklusif, produk gratis, dan kejutan di hari ulang tahun Anda.',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: _bgStart,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_bgStart, _bgEnd],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'THINK COFFEE',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _primaryDark,
                          letterSpacing: 1.5,
                          decoration: TextDecoration.none,
                          decorationColor: Colors.transparent,
                        ),
                      ),
                      _currentPage == _onboardingData.length - 1
                          ? CupertinoButton(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              onPressed: () {
                                Navigator.pushReplacementNamed(context, '/guest');
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _accent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Login',
                                  style: _poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            )
                          : CupertinoButton(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              onPressed: () {
                                _pageController.jumpToPage(_onboardingData.length - 1);
                              },
                              child: Text(
                                'Skip',
                                style: _poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: _textMuted,
                                ),
                              ),
                            ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _onboardingData.length,
                    onPageChanged: (int page) {
                      setState(() {
                        _currentPage = page;
                      });
                    },
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      final data = _onboardingData[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [_primaryDark, Color(0xFF4A3520)],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: _primaryDark.withValues(alpha: 0.15),
                                    blurRadius: 25,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Icon(
                                data['icon'],
                                color: data['iconColor'],
                                size: 56,
                              ),
                            ),
                            const SizedBox(height: 48),
                            Text(
                              data['title'],
                              textAlign: TextAlign.center,
                              style: GoogleFonts.playfairDisplay(
                                color: _primaryDark,
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                height: 1.2,
                                decoration: TextDecoration.none,
                                decorationColor: Colors.transparent,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              data['subtitle'],
                              textAlign: TextAlign.center,
                              style: _poppins(
                                fontSize: 14,
                                color: _textMuted,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 16, 32, 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(
                          _onboardingData.length,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(right: 8),
                            height: 8,
                            width: _currentPage == index ? 24 : 8,
                            decoration: BoxDecoration(
                              color: _currentPage == index ? _accent : _textMuted.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),

                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                        color: _primaryDark,
                        borderRadius: BorderRadius.circular(14),
                        onPressed: () async {
                          if (_currentPage == _onboardingData.length - 1) {
                            if (context.mounted) {
                              Navigator.pushReplacementNamed(context, '/guest');
                            }
                          } else {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        child: Text(
                          _currentPage == _onboardingData.length - 1 ? 'Get Started' : 'Next',
                          style: _poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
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
