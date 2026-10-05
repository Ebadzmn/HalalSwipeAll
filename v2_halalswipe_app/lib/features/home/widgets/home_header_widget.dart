import 'package:flutter/material.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/utils/app_typography.dart';

class HomeHeaderWidget extends StatelessWidget {
  final VoidCallback? onFilterTap;
  final VoidCallback? onLogoutTap;

  const HomeHeaderWidget({
    super.key,
    this.onFilterTap,
    this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: 10.0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.rosePink.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.rosePink,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                AppConstants.appName,
                style: AppTypography.wordmark(
                  color: AppColors.primaryBurgundy,
                  fontSize: 22,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: AppColors.darkText),
                onPressed: onFilterTap ?? () {},
              ),
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: AppColors.mutedText),
                onPressed: onLogoutTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
