import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_typography.dart';

class SplashContentWidget extends StatelessWidget {
  const SplashContentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. Large Brand Monogram / Logo
            Image.asset(
              'assets/logononcolor.png',
              width: 195,
              height: 195,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: AppColors.rosePink.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: AppColors.rosePink,
                    size: 70,
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // 2. HalalSwipe Wordmark
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Halal',
                    style: AppTypography.wordmark(
                      color: Colors.white,
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  TextSpan(
                    text: 'Swipe',
                    style: AppTypography.wordmark(
                      color: const Color(0xFFE93B6E),
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 3. Taglines: REAL PEOPLE / REAL INTENTIONS / BRIGHTER TOMORROWS
            Text(
              'REAL PEOPLE\nREAL INTENTIONS\nBRIGHTER TOMORROWS',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 3.5,
                height: 1.85,
              ),
            ),
            const SizedBox(height: 28),

            // 4. Pink Accent Pill Bar
            Container(
              width: 52,
              height: 4.5,
              decoration: BoxDecoration(
                color: const Color(0xFFE93B6E),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

