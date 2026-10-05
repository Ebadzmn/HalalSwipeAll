import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_typography.dart';
import '../../../../core/widgets/halal_wave_background.dart';
import '../../../../routes/app_routes.dart';
import '../controller/login_controller.dart';
import '../widgets/login_form_widget.dart';
import '../widgets/social_login_widget.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final LoginController _controller;

  @override
  void initState() {
    super.initState();
    _controller = LoginController();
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
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.defaultPadding * 1.5,
                vertical: 24,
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
                              width: 140,
                              height: 140,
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
                              width: 115,
                              height: 115,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 95,
                                  height: 95,
                                  decoration: BoxDecoration(
                                    color: AppColors.rosePink.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.favorite_rounded,
                                    color: AppColors.rosePink,
                                    size: 50,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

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
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(
                                text: 'Swipe',
                                style: AppTypography.wordmark(
                                  color: AppColors.rosePink,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // 3. Welcome Back Heading
                      Text(
                        'Welcome Back',
                        textAlign: TextAlign.center,
                        style: AppTypography.displayHeading(
                          color: AppColors.darkText,
                          fontSize: 24,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sign in to continue your halal journey',
                        textAlign: TextAlign.center,
                        style: AppTypography.helper(
                          color: AppColors.mutedText,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // 4. Login Form
                      LoginFormWidget(controller: _controller),
                      const SizedBox(height: 28),

                      // 5. Social Login
                      const SocialLoginWidget(),
                      const SizedBox(height: 32),

                      // 6. Sign Up Switch Action
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: AppTypography.body(
                              color: AppColors.mutedText,
                              fontSize: 14.5,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).pushReplacementNamed(AppRoutes.signup);
                            },
                            child: Text(
                              'Sign Up',
                              style: AppTypography.navigation(
                                color: AppColors.primaryBurgundy,
                                fontSize: 14.5,
                                isSelected: true,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

