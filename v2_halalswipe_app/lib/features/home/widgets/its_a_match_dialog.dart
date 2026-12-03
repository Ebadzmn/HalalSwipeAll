import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/safe_image.dart';
import '../../../routes/app_routes.dart';
import '../../roadmap/controller/roadmap_controller.dart';
import '../../profile_setup/controller/profile_setup_controller.dart';
import '../controller/home_controller.dart';

class ItsAMatchDialog extends StatefulWidget {
  final MatchProfile profile;
  final VoidCallback? onSendMessage;
  final VoidCallback? onKeepSwiping;

  const ItsAMatchDialog({
    super.key,
    required this.profile,
    this.onSendMessage,
    this.onKeepSwiping,
  });

  static Future<void> show(
    BuildContext context, {
    required MatchProfile profile,
    VoidCallback? onSendMessage,
    VoidCallback? onKeepSwiping,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "It's a Match",
      barrierColor: Colors.black.withValues(alpha: 0.55),
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (context, anim1, anim2) {
        return ItsAMatchDialog(
          profile: profile,
          onSendMessage: onSendMessage,
          onKeepSwiping: onKeepSwiping,
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        final curved = CurvedAnimation(parent: anim1, curve: Curves.easeOutBack);
        return Transform.scale(
          scale: 0.85 + (0.15 * curved.value),
          child: Opacity(
            opacity: anim1.value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<ItsAMatchDialog> createState() => _ItsAMatchDialogState();
}

class _ItsAMatchDialogState extends State<ItsAMatchDialog>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;
  late final AnimationController _petalsController;

  late final Animation<double> _leftAvatarSlide;
  late final Animation<double> _rightAvatarSlide;
  late final Animation<double> _heartScale;
  late final Animation<double> _textFade;
  late final Animation<double> _buttonsSlide;

  final List<_PetalParticle> _petals = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();

    // 1. Entrance animation sequence
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _leftAvatarSlide = Tween<double>(begin: -100, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.1, 0.65, curve: Curves.elasticOut),
      ),
    );

    _rightAvatarSlide = Tween<double>(begin: 100, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.1, 0.65, curve: Curves.elasticOut),
      ),
    );

    _heartScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 0.85, curve: Curves.bounceOut),
      ),
    );

    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _buttonsSlide = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // 2. Pulse Heart Animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    // 3. Falling Petals Animation
    _petalsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    // Generate random soft rose petals
    for (int i = 0; i < 18; i++) {
      _petals.add(
        _PetalParticle(
          x: _random.nextDouble(),
          y: _random.nextDouble(),
          size: 14 + _random.nextDouble() * 18,
          speed: 0.08 + _random.nextDouble() * 0.12,
          rotation: _random.nextDouble() * 2 * math.pi,
          rotationSpeed: (_random.nextDouble() - 0.5) * 2,
          opacity: 0.18 + _random.nextDouble() * 0.25,
        ),
      );
    }

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    _petalsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final setupController = ProfileSetupController();
    final matchedGender = widget.profile.gender.toUpperCase();
    final setupGender = setupController.gender.toUpperCase();
    final bool isCurrentUserMale = matchedGender == 'FEMALE'
        ? true
        : matchedGender == 'MALE'
            ? false
            : (setupGender == 'BROTHER' || setupGender == 'MALE');
    final userAvatarUrl = setupController.photos.isNotEmpty
        ? setupController.photos.first
        : (isCurrentUserMale
            ? 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=500&auto=format&fit=crop&q=80'
            : 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500&auto=format&fit=crop&q=80');

    return Scaffold(
      backgroundColor: const Color(0xFFFCF7F7), // Soft blush warm canvas
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Floating Rose Petals / Particle Effect
            AnimatedBuilder(
              animation: _petalsController,
              builder: (context, child) {
                return CustomPaint(
                  size: size,
                  painter: _PetalsPainter(
                    petals: _petals,
                    progress: _petalsController.value,
                  ),
                );
              },
            ),

            // 2. Main Dialog Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // Top Tag: 8. IT'S A MATCH
                  FadeTransition(
                    opacity: _textFade,
                    child: Text(
                      "8. IT'S A MATCH",
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF9E8B92),
                        letterSpacing: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Brand Monogram Logo
                  FadeTransition(
                    opacity: _textFade,
                    child: Image.asset(
                      'assets/logocolor.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/logononcolor.png',
                        width: 44,
                        height: 44,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title: It's a Match!
                  FadeTransition(
                    opacity: _textFade,
                    child: Text(
                      "It's a Match!",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF5E0B25),
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Subtitle: You and Amina liked each other.
                  FadeTransition(
                    opacity: _textFade,
                    child: Text(
                      "You and ${widget.profile.name} liked each other.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF6E5E64),
                      ),
                    ),
                  ),

                  const Spacer(flex: 2),

                  // 3. Centerpiece: Overlapping Avatars & Heart Badge
                  AnimatedBuilder(
                    animation: _entranceController,
                    builder: (context, child) {
                      return SizedBox(
                        height: 180,
                        width: double.infinity,
                        child: Center(
                          child: SizedBox(
                            width: 250,
                            height: 150,
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                // Left Avatar (User)
                                Positioned(
                                  left: 0 + _leftAvatarSlide.value,
                                  child: _buildAvatar(
                                    imageUrl: userAvatarUrl,
                                    isMale: isCurrentUserMale,
                                  ),
                                ),

                                // Right Avatar (Matched Profile)
                                Positioned(
                                  right: 0 - _rightAvatarSlide.value,
                                  child: _buildAvatar(
                                    imageUrl: widget.profile.imageUrl,
                                    isMale: !isCurrentUserMale,
                                  ),
                                ),

                                // Center Floating Heart Badge
                                ScaleTransition(
                                  scale: _heartScale,
                                  child: AnimatedBuilder(
                                    animation: _pulseController,
                                    builder: (context, child) {
                                      final pulse = 1.0 + (_pulseController.value * 0.08);
                                      return Transform.scale(
                                        scale: pulse,
                                        child: Container(
                                          width: 46,
                                          height: 46,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF5E0B25).withValues(alpha: 0.22),
                                                blurRadius: 16,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: const Center(
                                            child: Icon(
                                              Icons.favorite_rounded,
                                              color: Color(0xFF6E0D2A),
                                              size: 24,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const Spacer(flex: 3),

                  // 4. Action Buttons
                  AnimatedBuilder(
                    animation: _entranceController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _buttonsSlide.value),
                        child: Opacity(
                          opacity: _entranceController.value.clamp(0.0, 1.0),
                          child: Column(
                            children: [
                              // Button 1: Send a Message
                              SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    if (widget.onSendMessage != null) {
                                      widget.onSendMessage!();
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Opening chat with ${widget.profile.name}...'),
                                          behavior: SnackBarBehavior.floating,
                                          backgroundColor: const Color(0xFF6E0D2A),
                                        ),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF6E0D2A),
                                    foregroundColor: Colors.white,
                                    elevation: 4,
                                    shadowColor: const Color(0xFF6E0D2A).withValues(alpha: 0.35),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(27),
                                    ),
                                  ),
                                  child: Text(
                                    'Send a Message',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Button 2: Keep Swiping
                              SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    widget.onKeepSwiping?.call();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFDF0F3),
                                    foregroundColor: const Color(0xFF6E0D2A),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(27),
                                    ),
                                  ),
                                  child: Text(
                                    'Keep Swiping',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF6E0D2A),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),

                              // Link: Start Serious Exploration & Nikah Roadmap
                              InkWell(
                                onTap: () {
                                  Navigator.of(context).pop();
                                  RoadmapController().activateSeriousConnection(
                                    connectionId: widget.profile.id,
                                    partnerId: widget.profile.id,
                                    partnerName: widget.profile.name,
                                    partnerPhoto: widget.profile.imageUrl,
                                  );
                                  Navigator.of(context).pushNamed(AppRoutes.roadmap, arguments: widget.profile.id);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 10),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.favorite_outline_rounded, size: 14, color: Color(0xFF6E0D2A)),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Explore Nikah Roadmap Together',
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF6E0D2A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar({required String imageUrl, required bool isMale}) {
    return Container(
      width: 134,
      height: 134,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.white, width: 4.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5E0B25).withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: SafeImage.networkOrFile(
          imageUrl,
          width: 134,
          height: 134,
          fit: BoxFit.cover,
          fallbackWidget: Container(
            color: const Color(0xFFF0E5E8),
            child: Icon(
              isMale ? Icons.person_rounded : Icons.face_3_rounded,
              size: 64,
              color: const Color(0xFF6E0D2A),
            ),
          ),
        ),
      ),
    );
  }
}

// Particle model for petals
class _PetalParticle {
  double x;
  double y;
  final double size;
  final double speed;
  double rotation;
  final double rotationSpeed;
  final double opacity;

  _PetalParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.rotation,
    required this.rotationSpeed,
    required this.opacity,
  });
}

// Custom Painter for soft pink rose petals
class _PetalsPainter extends CustomPainter {
  final List<_PetalParticle> petals;
  final double progress;

  _PetalsPainter({required this.petals, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in petals) {
      final curY = ((p.y + (progress * p.speed * 4)) % 1.2) * size.height - (size.height * 0.1);
      final curX = (p.x * size.width) + (math.sin((progress * 2 * math.pi) + p.y * 10) * 16);
      final curRotation = p.rotation + (progress * p.rotationSpeed * 2 * math.pi);

      paint.color = const Color(0xFFE27C99).withValues(alpha: p.opacity);

      canvas.save();
      canvas.translate(curX, curY);
      canvas.rotate(curRotation);

      // Draw oval-shaped petal
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: p.size,
        height: p.size * 0.65,
      );
      canvas.drawOval(rect, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PetalsPainter oldDelegate) => true;
}
