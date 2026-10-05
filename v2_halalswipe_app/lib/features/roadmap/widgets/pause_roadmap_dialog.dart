import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';

class PauseRoadmapDialog extends StatelessWidget {
  final VoidCallback onConfirmPause;

  const PauseRoadmapDialog({super.key, required this.onConfirmPause});

  static Future<void> show(BuildContext context, {required VoidCallback onConfirmPause}) {
    return showDialog(
      context: context,
      builder: (context) => PauseRoadmapDialog(onConfirmPause: onConfirmPause),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFDE8EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.pause_circle_outline_rounded, color: AppColors.primaryBurgundy, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Pause Roadmap',
              style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Need time to reflect or discuss with your family? You can pause progression at any time without any pressure.',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.mutedText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          _buildAmanahAssurance(
            icon: Icons.check_circle_outline_rounded,
            title: 'No negative impact',
            desc: 'Pausing does NOT lower your reputation, Amanah score, or matching priority.',
          ),
          const SizedBox(height: 10),
          _buildAmanahAssurance(
            icon: Icons.lock_outline_rounded,
            title: 'Completely respectful',
            desc: 'Your chat history remains intact, and you can resume anytime with mutual respect.',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: GoogleFonts.inter(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedText,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirmPause();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBurgundy,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          child: Text(
            'Pause Journey',
            style: GoogleFonts.inter(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmanahAssurance({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF10B981), size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
              Text(
                desc,
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText, height: 1.3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
