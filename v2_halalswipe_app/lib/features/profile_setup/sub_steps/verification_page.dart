import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/profile_setup_controller.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final _controller = ProfileSetupController();

  // State flags for the 3 verification pillars
  bool _isIdVerified = true;
  bool _isSelfieVerified = true;
  bool _isPhotoReviewed = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF9),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar with back arrow
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.arrow_back_ios_rounded,
                      color: Color(0xFF0F172A),
                      size: 22,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),

                    // 1. Double Concentric Pink Circle with Shield Badge
                    Center(
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFFDE8EF), // Outer soft pink circle
                        ),
                        child: Center(
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFF7CAD7), // Inner tinted circle
                            ),
                            child: Center(
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Deep Burgundy Shield
                                  const Icon(
                                    Icons.shield_rounded,
                                    color: Color(0xFF8C1436),
                                    size: 42,
                                  ),
                                  // White Check inside
                                  const Positioned(
                                    top: 13,
                                    child: Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 2. Title: "Stay Authentic"
                    Text(
                      'Stay Authentic',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0A101D),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 3. Subtitle
                    Text(
                      'Verified profiles create\na safer and more trusted\ncommunity.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        color: const Color(0xFF64748B),
                        height: 1.45,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 36),

                    // 4. Three Verification Cards
                    _buildVerificationCard(
                      icon: Icons.badge_outlined,
                      title: 'ID Verification',
                      isVerified: _isIdVerified,
                      onTap: () {
                        setState(() => _isIdVerified = !_isIdVerified);
                      },
                    ),
                    const SizedBox(height: 14),

                    _buildVerificationCard(
                      icon: Icons.camera_alt_outlined,
                      title: 'Selfie Verification',
                      isVerified: _isSelfieVerified,
                      onTap: () {
                        setState(() => _isSelfieVerified = !_isSelfieVerified);
                      },
                    ),
                    const SizedBox(height: 14),

                    _buildVerificationCard(
                      icon: Icons.image_outlined,
                      title: 'Photo Review',
                      isVerified: _isPhotoReviewed,
                      onTap: () {
                        setState(() => _isPhotoReviewed = !_isPhotoReviewed);
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // 5. Bottom Action Button: "Get Verified"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    _controller.completeVerification();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Profile verification submitted successfully!'),
                        behavior: SnackBarBehavior.floating,
                        duration: Duration(seconds: 1),
                      ),
                    );
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8C1436), // Deep Burgundy
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: Text(
                    'Get Verified',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ),

            // 6. Footer Tagline: "Real People. Real Intentions."
            Padding(
              padding: const EdgeInsets.only(bottom: 16, top: 6),
              child: Text(
                'Real People. Real Intentions.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationCard({
    required IconData icon,
    required String title,
    required bool isVerified,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF1E6EA),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4C081B).withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                // Soft Pink Icon Badge
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE8EF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFF8C1436),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),

                // Title
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      color: const Color(0xFF0F172A),
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                // Green Checked Circle Icon
                if (isVerified)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF10B981), // Vibrant Green
                    size: 24,
                  )
                else
                  const Icon(
                    Icons.radio_button_unchecked_rounded,
                    color: Color(0xFFCBD5E1),
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
