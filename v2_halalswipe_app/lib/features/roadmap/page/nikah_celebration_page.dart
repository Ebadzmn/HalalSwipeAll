import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../models/roadmap_model.dart';

/// Fullscreen celebration page when Stage 7 (Nikah Roadmap) is completed
class NikahCelebrationPage extends StatefulWidget {
  final SeriousConnection connection;
  final VoidCallback? onBackToJourney;

  const NikahCelebrationPage({
    super.key,
    required this.connection,
    this.onBackToJourney,
  });

  static Future<void> show(
    BuildContext context, {
    required SeriousConnection connection,
    VoidCallback? onBackToJourney,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (context, animation, secondaryAnimation) => NikahCelebrationPage(
          connection: connection,
          onBackToJourney: onBackToJourney,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
      ),
    );
  }

  @override
  State<NikahCelebrationPage> createState() => _NikahCelebrationPageState();
}

class _NikahCelebrationPageState extends State<NikahCelebrationPage>
    with TickerProviderStateMixin {
  late final AnimationController _mainAnimController;
  late final AnimationController _confettiController;
  late final AnimationController _glowPulseController;

  // Animations
  late final Animation<double> _badgeScaleAnim;
  late final Animation<double> _titleFadeSlideAnim;
  late final Animation<double> _duaSlateAnim;
  late final Animation<double> _coupleFadeAnim;
  late final Animation<double> _actionsFadeAnim;

  // Confetti / sparkles data
  final List<_ParticleItem> _particles = [];
  final math.Random _rng = math.Random();

  @override
  void initState() {
    super.initState();

    _mainAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();

    _glowPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _badgeScaleAnim = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainAnimController,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _titleFadeSlideAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainAnimController,
        curve: const Interval(0.3, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _coupleFadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainAnimController,
        curve: const Interval(0.45, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _duaSlateAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainAnimController,
        curve: const Interval(0.6, 0.92, curve: Curves.easeOutCubic),
      ),
    );

    _actionsFadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainAnimController,
        curve: const Interval(0.75, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _spawnParticles();
    _mainAnimController.forward();
  }

  void _spawnParticles() {
    _particles.clear();
    final colors = [
      const Color(0xFFFFD700), // Gold
      const Color(0xFFFBBF24), // Amber
      const Color(0xFFF472B6), // Soft Pink
      const Color(0xFFFDE047), // Bright Gold
      const Color(0xFF34D399), // Emerald Barakah
      const Color(0xFFFFFFFF), // White twinkle
      const Color(0xFFFFAFD6), // Rose
    ];

    for (int i = 0; i < 60; i++) {
      _particles.add(
        _ParticleItem(
          x: _rng.nextDouble(),
          y: _rng.nextDouble() * 0.9,
          size: 4.0 + _rng.nextDouble() * 9.0,
          color: colors[_rng.nextInt(colors.length)],
          rotationSpeed: (_rng.nextDouble() - 0.5) * 4,
          fallSpeed: 0.25 + _rng.nextDouble() * 0.7,
          isHeart: _rng.nextInt(4) == 0,
          isStar: _rng.nextInt(3) == 0,
          initialRotation: _rng.nextDouble() * math.pi * 2,
        ),
      );
    }
  }

  @override
  void dispose() {
    _mainAnimController.dispose();
    _confettiController.dispose();
    _glowPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Deep rich royal gradient background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF2C040E),
                    Color(0xFF4A081A),
                    Color(0xFF6B0E27),
                    Color(0xFF1E020A),
                  ],
                  stops: [0.0, 0.35, 0.75, 1.0],
                ),
              ),
            ),
          ),

          // Animated Islamic Geometric / Stars Background Ambience
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _glowPulseController,
              builder: (context, _) {
                final pulse = _glowPulseController.value;
                return Opacity(
                  opacity: 0.15 + (pulse * 0.12),
                  child: CustomPaint(
                    painter: _IslamicPatternPainter(),
                  ),
                );
              },
            ),
          ),

          // Falling Confetti & Twinkles
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _confettiController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ConfettiPainter(
                    progress: _confettiController.value,
                    particles: _particles,
                  ),
                );
              },
            ),
          ),

          // Main Foreground Content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),

                  // Top Header / Close button
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      onPressed: () {
                        if (widget.onBackToJourney != null) {
                          widget.onBackToJourney!();
                        }
                        Navigator.of(context).pop();
                      },
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),

                  // Animated Golden Emblem / Ring with Glow
                  AnimatedBuilder(
                    animation: Listenable.merge([_badgeScaleAnim, _glowPulseController]),
                    builder: (context, child) {
                      final scale = _badgeScaleAnim.value;
                      final pulse = _glowPulseController.value;
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFFD700).withValues(alpha: 0.35 + (pulse * 0.25)),
                                blurRadius: 36,
                                spreadRadius: 8,
                              ),
                              BoxShadow(
                                color: AppColors.rosePink.withValues(alpha: 0.4),
                                blurRadius: 48,
                                spreadRadius: 4,
                              ),
                            ],
                            gradient: const RadialGradient(
                              colors: [
                                Color(0xFFFFF4D0),
                                Color(0xFFFFD700),
                                Color(0xFFB8860B),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 104,
                              height: 104,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [Color(0xFF5A081C), Color(0xFF38030F)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Shimmering Golden Rings Icon
                                  const Icon(
                                    Icons.favorite_rounded,
                                    color: Color(0xFFFFD700),
                                    size: 46,
                                  ),
                                  Positioned(
                                    top: 18,
                                    right: 22,
                                    child: Icon(
                                      Icons.auto_awesome_rounded,
                                      color: Colors.amber.shade200,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Animated Titles
                  AnimatedBuilder(
                    animation: _titleFadeSlideAnim,
                    builder: (context, child) {
                      final val = _titleFadeSlideAnim.value;
                      return Opacity(
                        opacity: val,
                        child: Transform.translate(
                          offset: Offset(0, 20 * (1 - val)),
                          child: Column(
                            children: [
                              // Islamic Tag
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD700).withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFFFD700).withValues(alpha: 0.6),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                      'ROADMAP COMPLETED • STAGE 7 OF 7',
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.1,
                                        color: const Color(0xFFFFD700),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              Text(
                                'Nikah Journey Completed!',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.2,
                                  height: 1.2,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                'Mubarak! You and ${widget.connection.partnerName} have completed all 7 intentional stages of compatibility.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFFFCD5E0),
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Couple Avatars Card
                  AnimatedBuilder(
                    animation: _coupleFadeAnim,
                    builder: (context, child) {
                      final val = _coupleFadeAnim.value;
                      return Opacity(
                        opacity: val,
                        child: Transform.scale(
                          scale: 0.9 + (0.1 * val),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Current User Avatar placeholder
                                _buildAvatarBadge(
                                  initial: 'You',
                                  isUser: true,
                                ),

                                // Connecting Heart Animation
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                                          border: Border.all(color: const Color(0xFFFFD700), width: 1.5),
                                        ),
                                        child: const Icon(
                                          Icons.favorite_rounded,
                                          color: Color(0xFFFFD700),
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '100% Match',
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFFFFD700),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Partner Avatar
                                _buildAvatarBadge(
                                  initial: widget.connection.partnerName,
                                  imageUrl: widget.connection.partnerPhoto,
                                  isUser: false,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Islamic Dua Banner (Barakallahu lakuma...)
                  AnimatedBuilder(
                    animation: _duaSlateAnim,
                    builder: (context, child) {
                      final val = _duaSlateAnim.value;
                      return Opacity(
                        opacity: val,
                        child: Transform.translate(
                          offset: Offset(0, 24 * (1 - val)),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF5A081C).withValues(alpha: 0.85),
                                  const Color(0xFF38030F).withValues(alpha: 0.95),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                                width: 1.2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'بَارَكَ اللَّهُ لَكَ وَبَارَكَ عَلَيْكَ وَجَمَعَ بَيْنَكُمَا فِي خَيْرٍ',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.amiri(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFFFFE082),
                                    height: 1.8,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '"May Allah bless for you, and shower His blessings upon you, and unite you both in goodness."',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 12.5,
                                    fontStyle: FontStyle.italic,
                                    color: const Color(0xFFFCE7EE),
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '(Sunan Abi Dawud 2130)',
                                  style: GoogleFonts.inter(
                                    fontSize: 10.5,
                                    color: const Color(0xFFF9A8D4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  AnimatedBuilder(
                    animation: _actionsFadeAnim,
                    builder: (context, child) {
                      final val = _actionsFadeAnim.value;
                      return Opacity(
                        opacity: val,
                        child: Column(
                          children: [
                            // Primary Action Button (View Real-world Checklist)
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  if (widget.onBackToJourney != null) {
                                    widget.onBackToJourney!();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFD700),
                                  foregroundColor: const Color(0xFF38030F),
                                  elevation: 4,
                                  shadowColor: const Color(0xFFFFD700).withValues(alpha: 0.4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.checklist_rounded, size: 20, color: Color(0xFF38030F)),
                                    const SizedBox(width: 8),
                                    Text(
                                      'View Real-World Nikah Checklist',
                                      style: GoogleFonts.inter(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF38030F),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Return to Chat / Messages
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              ),
                              child: Text(
                                'Close & Return to Roadmap',
                                style: GoogleFonts.inter(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFFBCFE8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarBadge({
    required String initial,
    String? imageUrl,
    required bool isUser,
  }) {
    return Column(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isUser ? const Color(0xFFF472B6) : const Color(0xFFFFD700),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(34),
            child: (imageUrl != null && imageUrl.isNotEmpty)
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildFallbackAvatar(initial, isUser),
                  )
                : _buildFallbackAvatar(initial, isUser),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isUser ? 'You' : initial,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackAvatar(String name, bool isUser) {
    return Container(
      color: isUser ? AppColors.rosePink : const Color(0xFFB8860B),
      child: Center(
        child: isUser
            ? const Icon(Icons.person_rounded, color: Colors.white, size: 32)
            : Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'P',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

/// Helper data class for confetti and floating sparkles
class _ParticleItem {
  double x;
  double y;
  final double size;
  final Color color;
  final double rotationSpeed;
  final double fallSpeed;
  final bool isHeart;
  final bool isStar;
  final double initialRotation;

  _ParticleItem({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
    required this.rotationSpeed,
    required this.fallSpeed,
    required this.isHeart,
    required this.isStar,
    required this.initialRotation,
  });
}

/// Custom painter for shimmering confetti and particle hearts
class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_ParticleItem> particles;

  _ConfettiPainter({required this.progress, required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final currentY = ((p.y + (progress * p.fallSpeed)) % 1.1) * size.height;
      final currentX = (p.x * size.width) + (math.sin((progress * 4) + (p.y * 10)) * 14);
      final rotation = p.initialRotation + (progress * p.rotationSpeed * math.pi * 2);

      canvas.save();
      canvas.translate(currentX, currentY);
      canvas.rotate(rotation);

      paint.color = p.color.withValues(alpha: 0.85);

      if (p.isHeart) {
        _drawSmallHeart(canvas, paint, p.size);
      } else if (p.isStar) {
        _drawSmallStar(canvas, paint, p.size);
      } else {
        // Rectangle confetti piece
        final rect = Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(1.5)), paint);
      }

      canvas.restore();
    }
  }

  void _drawSmallHeart(Canvas canvas, Paint paint, double size) {
    final path = Path();
    final width = size;
    final height = size;
    path.moveTo(0, height * 0.3);
    path.cubicTo(-width * 0.5, -height * 0.2, -width * 0.6, height * 0.5, 0, height * 0.9);
    path.cubicTo(width * 0.6, height * 0.5, width * 0.5, -height * 0.2, 0, height * 0.3);
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawSmallStar(Canvas canvas, Paint paint, double size) {
    final path = Path();
    final double radius = size * 0.5;
    for (int i = 0; i < 5; i++) {
      final angle = (i * 4 * math.pi) / 5 - (math.pi / 2);
      final x = radius * math.cos(angle);
      final y = radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}

/// Subtle Islamic geometric ornamental background painter
class _IslamicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    const double step = 64;
    for (double x = 0; x < size.width + step; x += step) {
      for (double y = 0; y < size.height + step; y += step) {
        canvas.drawCircle(Offset(x, y), step * 0.4, paint);
        // Cross lines
        canvas.drawLine(Offset(x - 8, y), Offset(x + 8, y), paint);
        canvas.drawLine(Offset(x, y - 8), Offset(x, y + 8), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _IslamicPatternPainter oldDelegate) => false;
}
