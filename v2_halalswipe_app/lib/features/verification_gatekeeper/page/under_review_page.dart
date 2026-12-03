import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/services/storage_service.dart';
import '../../../routes/app_routes.dart';
import '../../profile/data/user_repository.dart';
import '../../profile_setup/controller/profile_setup_controller.dart';
import '../../profile_setup/sub_steps/verification_page.dart';

class UnderReviewPage extends StatefulWidget {
  final String? rejectionReason;
  final bool isRejected;

  const UnderReviewPage({
    super.key,
    this.rejectionReason,
    this.isRejected = false,
  });

  @override
  State<UnderReviewPage> createState() => _UnderReviewPageState();
}

class _UnderReviewPageState extends State<UnderReviewPage> {
  final UserRepository _userRepository = UserRepository(ServiceLocator.networkCaller);
  final StorageService _storageService = ServiceLocator.storageService;
  bool _isChecking = false;

  Future<void> _checkStatus() async {
    setState(() => _isChecking = true);
    try {
      final res = await _userRepository.getProfile();
      if (res.isSuccess && res.data != null) {
        final data = res.data!['data'] ?? res.data!;
        final status = data['verificationStatus'] ?? 'UNVERIFIED';

        if (status == 'APPROVED') {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Alhamdulillah! Your verification has been approved.'),
                backgroundColor: Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
              ),
            );
            Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
          }
          return;
        } else if (status == 'REJECTED') {
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => UnderReviewPage(
                  isRejected: true,
                  rejectionReason: data['rejectionReason'] ?? 'Please re-upload clear documents.',
                ),
              ),
            );
          }
          return;
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Your profile is still under review by our team.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not refresh status. Please check your internet.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  Future<void> _handleLogout() async {
    await _storageService.clearSession();
    ProfileSetupController().reset();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.welcome, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRejected = widget.isRejected;

    return PopScope(
      canPop: false, // Disallow hardware back button bypass
      child: Scaffold(
        backgroundColor: const Color(0xFFFCFAF9),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                // Top App Bar / Brand
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'HalalSwipe',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF8C1436),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _handleLogout,
                      icon: const Icon(Icons.logout_rounded, size: 16, color: Color(0xFF64748B)),
                      label: Text(
                        'Logout',
                        style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 30),

                        // Animated Center Badge
                        Center(
                          child: Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isRejected ? const Color(0xFFFFE4E6) : const Color(0xFFFDE8EF),
                            ),
                            child: Center(
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isRejected ? const Color(0xFFFECDD3) : const Color(0xFFF7CAD7),
                                ),
                                child: Center(
                                  child: Icon(
                                    isRejected ? Icons.warning_amber_rounded : Icons.hourglass_top_rounded,
                                    color: isRejected ? const Color(0xFFE11D48) : const Color(0xFF8C1436),
                                    size: 42,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Title
                        Text(
                          isRejected ? 'Verification Needs Attention' : 'Verification Under Review',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0F172A),
                            letterSpacing: -0.4,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Subtitle
                        Text(
                          isRejected
                              ? 'Our moderation team was unable to approve your submitted documents.'
                              : 'Your government-issued ID & live selfie have been securely received. To maintain an authentic and halal space, every profile is manually inspected before activation.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 14.5,
                            color: const Color(0xFF64748B),
                            height: 1.5,
                            fontWeight: FontWeight.w400,
                          ),
                        ),

                        const SizedBox(height: 28),

                        if (isRejected && widget.rejectionReason != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(bottom: 24),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1F2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFFECDD3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.info_outline, size: 18, color: Color(0xFFBE123C)),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Reason from Moderator:',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFFBE123C),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.rejectionReason!,
                                  style: GoogleFonts.inter(
                                    fontSize: 13.5,
                                    color: const Color(0xFF881337),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          // 3 Trust & Security Badges
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFF1E6EA)),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF4C081B).withValues(alpha: 0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                _buildTrustItem(
                                  icon: Icons.shield_outlined,
                                  title: '100% Genuine Profiles',
                                  desc: 'Eliminating fake and duplicate accounts.',
                                ),
                                const Divider(height: 20, color: Color(0xFFF1F5F9)),
                                _buildTrustItem(
                                  icon: Icons.timer_outlined,
                                  title: 'Quick Verification Turnaround',
                                  desc: 'Usually reviewed within 2 to 6 hours.',
                                ),
                                const Divider(height: 20, color: Color(0xFFF1F5F9)),
                                _buildTrustItem(
                                  icon: Icons.notifications_active_outlined,
                                  title: 'Instant Notification',
                                  desc: 'You will be notified immediately upon approval.',
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Bottom CTA
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    children: [
                      if (isRejected)
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => VerificationPage(
                                    isRejected: true,
                                    rejectionReason: widget.rejectionReason,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8C1436),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26),
                              ),
                            ),
                            child: Text(
                              'Re-Submit Documents',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isChecking ? null : _checkStatus,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8C1436),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26),
                              ),
                            ),
                            child: _isChecking
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.refresh_rounded, size: 18, color: Colors.white),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Check Status',
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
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

  Widget _buildTrustItem({required IconData icon, required String title, required String desc}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFDE8EF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF8C1436)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
