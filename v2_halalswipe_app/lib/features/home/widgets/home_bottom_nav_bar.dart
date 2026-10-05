import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0xFFF1E6EA),
            width: 1.0,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                selectedIcon: Icons.favorite_rounded,
                unselectedIcon: Icons.favorite_border_rounded,
                label: 'Matches',
              ),
              _buildNavItem(
                index: 1,
                selectedIcon: Icons.chat_bubble_rounded,
                unselectedIcon: Icons.chat_bubble_outline_rounded,
                label: 'Messages',
              ),
              _buildNavItem(
                index: 2,
                selectedIcon: Icons.auto_awesome,
                unselectedIcon: Icons.auto_awesome_outlined,
                label: 'Azura',
              ),
              _buildNavItem(
                index: 3,
                selectedIcon: Icons.person_rounded,
                unselectedIcon: Icons.person_outline_rounded,
                label: 'Profile',
              ),
              _buildNavItem(
                index: 4,
                selectedIcon: Icons.groups_rounded,
                unselectedIcon: Icons.groups_outlined,
                label: 'Ummah',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData selectedIcon,
    required IconData unselectedIcon,
    required String label,
  }) {
    final isSelected = currentIndex == index;
    const activeColor = Color(0xFF6E0D2A); // Deep Burgundy
    const inactiveColor = Color(0xFF9E8B92); // Muted Pinkish Slate

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        splashColor: activeColor.withValues(alpha: 0.08),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? selectedIcon : unselectedIcon,
              color: isSelected ? activeColor : inactiveColor,
              size: 23,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
