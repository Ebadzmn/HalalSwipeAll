import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'headline': 'Welcome to\na More Meaningful\nWay to Connect',
      'items': [
        {
          'icon': Icons.people_outline_rounded,
          'title': 'Real People',
        },
        {
          'icon': Icons.favorite_border_rounded,
          'title': 'Real Intentions',
        },
        {
          'icon': Icons.favorite_rounded,
          'title': 'Lasting Love',
        },
      ],
    },
    {
      'headline': 'Values First,\nPure & Halal\nIntentions',
      'items': [
        {
          'icon': Icons.verified_user_outlined,
          'title': 'Verified Profiles',
        },
        {
          'icon': Icons.shield_outlined,
          'title': 'Wali Involvement',
        },
        {
          'icon': Icons.mosque_outlined,
          'title': 'Deen Focused',
        },
      ],
    },
    {
      'headline': 'Find Someone\nWorth Building\nTomorrow With',
      'items': [
        {
          'icon': Icons.chat_bubble_outline_rounded,
          'title': 'Private & Respectful',
        },
        {
          'icon': Icons.auto_awesome_outlined,
          'title': 'High Compatibility',
        },
        {
          'icon': Icons.favorite_rounded,
          'title': 'Sunnah Marriage',
        },
      ],
    },
  ];

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.signup);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F8), // Warm light cream blush
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Custom Multi-Layer Organic Wave Background
          const CustomPaint(
            painter: _OnboardingWavePainter(),
          ),

          // 2. Safe Area Content
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header: Logo + Brand Wordmark
                Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo Emblem
                        Image.asset(
                          'assets/logocolor.png',
                          width: 58,
                          height: 58,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Image.asset(
                            'assets/logononcolor.png',
                            width: 58,
                            height: 58,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Wordmark
                        Text(
                          'HalalSwipe',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF5A0820),
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 42),

                // Main PageView for Content Slides
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemCount: _pages.length,
                    itemBuilder: (context, index) {
                      final pageData = _pages[index];
                      final items = pageData['items'] as List<Map<String, dynamic>>;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Headline
                            Text(
                              pageData['headline'],
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF4A0518),
                                height: 1.18,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 38),

                            // 3 Value Proposition Items
                            ...items.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 22.0),
                                child: Row(
                                  children: [
                                    // Circle Icon Container
                                    Container(
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFFDEEF2),
                                        border: Border.all(
                                          color: const Color(0xFFF3CBD5),
                                          width: 1.2,
                                        ),
                                      ),
                                      child: Icon(
                                        item['icon'] as IconData,
                                        color: const Color(0xFF6B0E28),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 18),

                                    // Item Title
                                    Text(
                                      item['title'] as String,
                                      style: GoogleFonts.playfairDisplay(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF4A0518),
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Area with Page Indicators and "Next Step" Button on last step
                Padding(
                  padding: const EdgeInsets.only(left: 28.0, right: 28.0, bottom: 22.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // "Next Step" button visible on the last step
                      AnimatedCrossFade(
                        firstChild: const SizedBox(height: 0, width: double.infinity),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(bottom: 14.0),
                          child: Container(
                            width: double.infinity,
                            height: 54,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(27),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFF05282), // Bright Rose
                                  Color(0xFFD83B6A), // Rich Pink
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.20),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(27),
                                onTap: _onNext,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Spacer(),
                                      Text(
                                        'Next Step',
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontSize: 16.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        crossFadeState: _currentPage == _pages.length - 1
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 250),
                      ),

                      // Page Indicators
                      GestureDetector(
                        onTap: _onNext,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _pages.length,
                              (dotIndex) => AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                                width: _currentPage == dotIndex ? 26 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: _currentPage == dotIndex
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.50),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom Wave Painter creating the exact multi-tone burgundy waves from the design
class _OnboardingWavePainter extends CustomPainter {
  const _OnboardingWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Layer 1 (Upper Soft Rose/Burgundy Flow)
    final wave1Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFFE5A6B6).withValues(alpha: 0.60),
          const Color(0xFFC96983).withValues(alpha: 0.70),
        ],
      ).createShader(rect);

    final path1 = Path();
    path1.moveTo(0, size.height * 0.92);
    path1.cubicTo(
      size.width * 0.30,
      size.height * 0.93,
      size.width * 0.65,
      size.height * 0.84,
      size.width,
      size.height * 0.86,
    );
    path1.lineTo(size.width, size.height);
    path1.lineTo(0, size.height);
    path1.close();
    canvas.drawPath(path1, wave1Paint);

    // 2. Layer 2 (Middle Rich Velvet Burgundy Flow)
    final wave2Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          const Color(0xFF9E2A4D).withValues(alpha: 0.90),
          const Color(0xFF7D1837).withValues(alpha: 0.95),
        ],
      ).createShader(rect);

    final path2 = Path();
    path2.moveTo(0, size.height * 0.96);
    path2.cubicTo(
      size.width * 0.32,
      size.height * 0.94,
      size.width * 0.62,
      size.height * 0.87,
      size.width,
      size.height * 0.90,
    );
    path2.lineTo(size.width, size.height);
    path2.lineTo(0, size.height);
    path2.close();
    canvas.drawPath(path2, wave2Paint);

    // 3. Layer 3 (Deep Bottom Wine Ribbon where page indicators sit)
    final wave3Paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF5E0B24),
          Color(0xFF3F0516),
        ],
      ).createShader(rect);

    final path3 = Path();
    path3.moveTo(0, size.height * 0.99);
    path3.cubicTo(
      size.width * 0.35,
      size.height * 0.97,
      size.width * 0.68,
      size.height * 0.90,
      size.width,
      size.height * 0.93,
    );
    path3.lineTo(size.width, size.height);
    path3.lineTo(0, size.height);
    path3.close();
    canvas.drawPath(path3, wave3Paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
