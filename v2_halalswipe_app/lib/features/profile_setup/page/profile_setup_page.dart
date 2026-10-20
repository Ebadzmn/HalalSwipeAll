import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';
import '../controller/profile_setup_controller.dart';
import '../sub_steps/basic_info_page.dart';
import '../sub_steps/dealbreakers_page.dart';
import '../sub_steps/deen_practice_page.dart';
import '../sub_steps/intentions_page.dart';
import '../sub_steps/lifestyle_values_page.dart';
import '../sub_steps/looking_for_page.dart';
import '../sub_steps/verification_page.dart';

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final ProfileSetupController _controller = ProfileSetupController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _controller.fetchProfileData();
      if (!mounted) return;
      if (_controller.verificationStatus == 'PENDING_REVIEW') {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.underReview,
          (route) => false,
        );
      } else if (_controller.completedCount == 6) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF9),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, child) {
            final progress = _controller.progressPercentage;
            final progressPercentText = (progress * 100).toInt();

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Back Navigation Arrow
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.arrow_back_ios_rounded,
                            color: Color(0xFF0F172A),
                            size: 22,
                          ),
                          onPressed: () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            } else {
                              Navigator.of(context).pushReplacementNamed(AppRoutes.signup);
                            }
                          },
                        ),
                        const SizedBox(height: 20),

                        // 2. Heading: "Let's Set Up Your Profile"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "Let's Set Up\nYour Profile",
                              style: GoogleFonts.inter(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0A101D),
                                height: 1.22,
                                letterSpacing: -0.6,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDE8EF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$progressPercentText% Completed',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFFE83D6D),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // 3. Horizontal Progress Bar (Pink fill + Soft Pink Track)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            height: 6,
                            width: double.infinity,
                            color: const Color(0xFFFDE8EF),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: progress > 0.05 ? progress : 0.08,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE83D6D),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // 4. Setup Step Cards List
                        _buildStepCard(
                          title: 'Basic Information',
                          stepNumber: 1,
                          icon: Icons.photo_size_select_actual_rounded,
                          isCompleted: _controller.isBasicInfoDone,
                          isLocked: false, // Step 1 is always unlocked
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(builder: (context) => const BasicInfoPage()),
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        _buildStepCard(
                          title: 'Lifestyle & Values',
                          stepNumber: 2,
                          icon: Icons.home_rounded,
                          isCompleted: _controller.isLifestyleDone,
                          isLocked: !_controller.isBasicInfoDone,
                          onTap: () async {
                            if (!_controller.isBasicInfoDone) {
                              _showLockedStepNotice('Please complete Step 1 (Basic Information) first.');
                              return;
                            }
                            await Navigator.of(context).push(
                              MaterialPageRoute(builder: (context) => const LifestyleValuesPage()),
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        _buildStepCard(
                          title: 'Deen & Practice',
                          stepNumber: 3,
                          icon: Icons.nightlight_round,
                          isCompleted: _controller.isDeenDone,
                          isLocked: !_controller.isLifestyleDone,
                          onTap: () async {
                            if (!_controller.isLifestyleDone) {
                              _showLockedStepNotice('Please complete Step 2 (Lifestyle & Values) first.');
                              return;
                            }
                            await Navigator.of(context).push(
                              MaterialPageRoute(builder: (context) => const DeenPracticePage()),
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        _buildStepCard(
                          title: 'Your Intentions',
                          stepNumber: 4,
                          icon: Icons.favorite_rounded,
                          isCompleted: _controller.isLookingForDone,
                          isLocked: !_controller.isDeenDone,
                          onTap: () async {
                            if (!_controller.isDeenDone) {
                              _showLockedStepNotice('Please complete Step 3 (Deen & Practice) first.');
                              return;
                            }
                            await Navigator.of(context).push(
                              MaterialPageRoute(builder: (context) => const IntentionsPage()),
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        _buildStepCard(
                          title: 'Dealbreakers',
                          stepNumber: 5,
                          icon: Icons.block_rounded,
                          isCompleted: _controller.isDealbreakersDone,
                          isLocked: !_controller.isLookingForDone,
                          onTap: () async {
                            if (!_controller.isLookingForDone) {
                              _showLockedStepNotice('Please complete Step 4 (Your Intentions) first.');
                              return;
                            }
                            await Navigator.of(context).push(
                              MaterialPageRoute(builder: (context) => const DealbreakersPage()),
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        _buildStepCard(
                          title: 'Verification',
                          stepNumber: 6,
                          icon: Icons.verified_user_rounded,
                          isCompleted: _controller.isVerificationDone,
                          isLocked: !_controller.isDealbreakersDone,
                          onTap: () async {
                            if (!_controller.isDealbreakersDone) {
                              _showLockedStepNotice('Please complete Step 5 (Dealbreakers) first.');
                              return;
                            }
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => VerificationPage(
                                  isRejected: _controller.verificationStatus == 'REJECTED',
                                  rejectionReason: _controller.rejectionReason,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),

                // 5. Bottom Continue Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_controller.completedCount == 6) {
                          // All 6 steps complete!
                          final success = await _controller.completeEntireSetup();
                          if (context.mounted) {
                            if (success) {
                              if (_controller.verificationStatus == 'APPROVED') {
                                Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                              } else {
                                Navigator.of(context).pushNamedAndRemoveUntil(
                                  AppRoutes.underReview,
                                  (route) => false,
                                );
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Failed to finalize profile. Please try again.')),
                              );
                            }
                          }
                        } else {
                          // Navigate automatically to the first unfinished step
                          _navigateToNextUnfinishedStep();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _controller.completedCount == 6
                            ? const Color(0xFF2E7D32) // Green for Ready
                            : const Color(0xFF8C1436), // Deep Burgundy
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: Text(
                        _controller.completedCount == 6
                            ? 'Finish & Explore Matches 🚀'
                            : 'Continue Step ${_controller.completedCount + 1} of 6',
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
              ],
            );
          },
        ),
      ),
    );
  }

  void _showLockedStepNotice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.lock_outline_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF4C081B),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _navigateToNextUnfinishedStep() {
    if (!_controller.isBasicInfoDone) {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const BasicInfoPage()));
    } else if (!_controller.isLifestyleDone) {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const LifestyleValuesPage()));
    } else if (!_controller.isDeenDone) {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const DeenPracticePage()));
    } else if (!_controller.isLookingForDone) {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const IntentionsPage()));
    } else if (!_controller.isDealbreakersDone) {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const DealbreakersPage()));
    } else if (!_controller.isVerificationDone) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => VerificationPage(
            isRejected: _controller.verificationStatus == 'REJECTED',
            rejectionReason: _controller.rejectionReason,
          ),
        ),
      );
    }
  }

  Widget _buildStepCard({
    required String title,
    required int stepNumber,
    required IconData icon,
    required bool isCompleted,
    required bool isLocked,
    required VoidCallback onTap,
  }) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: isLocked ? 0.6 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: isLocked ? const Color(0xFFF9F7F8) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isCompleted
                ? const Color(0xFF2E7D32).withValues(alpha: 0.3)
                : isLocked
                    ? const Color(0xFFEBE2E6)
                    : const Color(0xFFF1E6EA),
            width: isCompleted ? 1.4 : 1.1,
          ),
          boxShadow: isLocked
              ? []
              : [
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Step Icon Tile (Green if Done, Gray if Locked, Burgundy if Active)
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFF2E7D32)
                          : isLocked
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF8C1436),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isCompleted
                          ? Icons.check_rounded
                          : isLocked
                              ? Icons.lock_outline_rounded
                              : icon,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Title and Subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step $stepNumber',
                          style: GoogleFonts.inter(
                            color: isLocked ? const Color(0xFF94A3B8) : const Color(0xFF8C1436),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          title,
                          style: GoogleFonts.inter(
                            color: isLocked ? const Color(0xFF64748B) : const Color(0xFF0F172A),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Status Badge, Lock or Chevron Arrow Right
                  if (isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF2E7D32), size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Done',
                            style: GoogleFonts.inter(
                              color: const Color(0xFF2E7D32),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (isLocked)
                    const Icon(
                      Icons.lock_rounded,
                      color: Color(0xFFCBD5E1),
                      size: 18,
                    )
                  else
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF8C1436),
                      size: 16,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
