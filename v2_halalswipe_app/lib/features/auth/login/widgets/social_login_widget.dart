import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_typography.dart';

class SocialLoginWidget extends StatelessWidget {
  const SocialLoginWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Divider(
                color: const Color(0xFF4C081B).withValues(alpha: 0.12),
                thickness: 1,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Or continue with',
                style: AppTypography.helper(
                  color: AppColors.mutedText.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                color: const Color(0xFF4C081B).withValues(alpha: 0.12),
                thickness: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _buildSocialCard(
                icon: Icons.g_mobiledata_rounded,
                iconSize: 32,
                iconColor: const Color(0xFFEA4335),
                label: 'Google',
                onTap: () {},
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildSocialCard(
                icon: Icons.apple_rounded,
                iconSize: 24,
                iconColor: Colors.black87,
                label: 'Apple',
                onTap: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSocialCard({
    required IconData icon,
    required double iconSize,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1E4E8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4C081B).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: iconSize, color: iconColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTypography.navigation(
                  color: AppColors.darkText,
                  fontSize: 14.5,
                  isSelected: true,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

