import 'package:flutter/material.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/utils/app_typography.dart';
import '../controller/home_controller.dart';

class HomeItemWidget extends StatelessWidget {
  final MatchProfile item;
  final VoidCallback onLike;
  final VoidCallback onPass;

  const HomeItemWidget({
    super.key,
    required this.item,
    required this.onLike,
    required this.onPass,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: AppColors.borderLight, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBurgundy.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Profile Photo & Badges Area
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.softBlush, AppColors.warmCream],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (item.imageUrl.isNotEmpty)
                    Image.network(
                      item.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Icon(
                          Icons.person_rounded,
                          size: 110,
                          color: AppColors.primaryBurgundy.withValues(
                            alpha: 0.25,
                          ),
                        ),
                      ),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      (loadingProgress.expectedTotalBytes ?? 1)
                                : null,
                            color: AppColors.rosePink,
                          ),
                        );
                      },
                    )
                  else
                    Center(
                      child: Icon(
                        Icons.person_rounded,
                        size: 110,
                        color: AppColors.primaryBurgundy.withValues(
                          alpha: 0.25,
                        ),
                      ),
                    ),
                  // Gradient overlay for bottom text contrast
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 120,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.65),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Top Compatibility Badge
                  Positioned(
                    top: 14,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.borderLight),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: AppColors.rosePink,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${item.matchPercentage}% Match',
                            style: AppTypography.navigation(
                              color: AppColors.rosePink,
                              fontSize: 12,
                              isSelected: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Name and City Bottom Overlay
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.name}, ${item.age}',
                          style: AppTypography.cardTitle(
                            color: AppColors.white,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.work_outline,
                              size: 15,
                              color: AppColors.white.withValues(alpha: 0.85),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item.profession,
                              style: AppTypography.helper(
                                color: AppColors.white.withValues(alpha: 0.85),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: AppColors.white.withValues(alpha: 0.85),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item.city,
                              style: AppTypography.helper(
                                color: AppColors.white.withValues(alpha: 0.85),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bio & Action Buttons
          Padding(
            padding: const EdgeInsets.all(AppConstants.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About Me',
                  style: AppTypography.navigation(
                    color: AppColors.darkText,
                    fontSize: 14,
                    isSelected: true,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.bio,
                  style: AppTypography.body(
                    color: AppColors.mutedText,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(
                      icon: Icons.close_rounded,
                      color: AppColors.mutedText,
                      bgBorderColor: AppColors.borderLight,
                      onTap: onPass,
                    ),
                    _buildActionButton(
                      icon: Icons.star_rounded,
                      color: AppColors.brightPink,
                      bgBorderColor: AppColors.brightPink.withValues(
                        alpha: 0.3,
                      ),
                      size: 52,
                      iconSize: 28,
                      onTap: () {},
                    ),
                    _buildActionButton(
                      icon: Icons.favorite_rounded,
                      color: AppColors.rosePink,
                      bgBorderColor: AppColors.rosePink.withValues(alpha: 0.3),
                      isPrimary: true,
                      onTap: onLike,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required Color bgBorderColor,
    required VoidCallback onTap,
    double size = 60,
    double iconSize = 32,
    bool isPrimary = false,
  }) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isPrimary ? AppColors.rosePink : AppColors.white,
          border: Border.all(
            color: isPrimary ? AppColors.rosePink : bgBorderColor,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (isPrimary ? AppColors.rosePink : AppColors.deepBurgundy)
                  .withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: isPrimary ? AppColors.white : color,
          size: iconSize,
        ),
      ),
    );
  }
}
