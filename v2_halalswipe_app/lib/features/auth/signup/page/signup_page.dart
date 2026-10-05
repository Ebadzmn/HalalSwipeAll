import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_typography.dart';
import '../../../../core/widgets/halal_wave_background.dart';
import '../../../../routes/app_routes.dart';
import '../controller/signup_controller.dart';
import '../widgets/signup_form_widget.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  late final SignupController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SignupController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HalalWaveBackground(
        mode: WaveThemeMode.light,
        child: SafeArea(
          child: Column(
            children: [
              // Custom Clean Navigation Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFF1E4E8), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4C081B).withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF4C081B),
                          size: 18,
                        ),
                        onPressed: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          } else {
                            Navigator.of(context).pushReplacementNamed(AppRoutes.login);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.defaultPadding * 1.5,
                      vertical: 12,
                    ),
                    child: ListenableBuilder(
                      listenable: _controller,
                      builder: (context, child) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Brand Logo with Soft Glow
                            Center(
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 135,
                                    height: 135,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          AppColors.rosePink.withValues(alpha: 0.18),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                  Image.asset(
                                    'assets/logocolor.png',
                                    width: 110,
                                    height: 110,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 90,
                                        height: 90,
                                        decoration: BoxDecoration(
                                          color: AppColors.rosePink.withValues(alpha: 0.12),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.favorite_rounded,
                                          color: AppColors.rosePink,
                                          size: 48,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // 2. HalalSwipe Dual-Color Wordmark
                            Center(
                              child: RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Halal',
                                      style: AppTypography.wordmark(
                                        color: const Color(0xFF4C081B),
                                        fontSize: 26,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Swipe',
                                      style: AppTypography.wordmark(
                                        color: AppColors.rosePink,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // 3. Create Account Heading
                            Text(
                              'Create Account',
                              textAlign: TextAlign.center,
                              style: AppTypography.displayHeading(
                                color: AppColors.darkText,
                                fontSize: 24,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Start your journey to a blessed union',
                              textAlign: TextAlign.center,
                              style: AppTypography.helper(
                                color: AppColors.mutedText,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 28),

                            // 4. Form Widget
                            SignupFormWidget(controller: _controller),
                            const SizedBox(height: 28),

                            // 5. Switch to Login Action
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Already have an account? ',
                                  style: AppTypography.body(
                                    color: AppColors.mutedText,
                                    fontSize: 14.5,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
                                  },
                                  child: Text(
                                    'Sign In',
                                    style: AppTypography.navigation(
                                      color: AppColors.primaryBurgundy,
                                      fontSize: 14.5,
                                      isSelected: true,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                        );
                      },
                    ),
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

