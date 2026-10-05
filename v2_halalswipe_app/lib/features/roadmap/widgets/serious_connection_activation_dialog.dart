import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';

class SeriousConnectionActivationDialog extends StatelessWidget {
  final String partnerName;
  final String partnerPhoto;
  final VoidCallback onConfirmStart;

  const SeriousConnectionActivationDialog({
    super.key,
    required this.partnerName,
    required this.partnerPhoto,
    required this.onConfirmStart,
  });

  static Future<void> show(
    BuildContext context, {
    required String partnerName,
    required String partnerPhoto,
    required VoidCallback onConfirmStart,
  }) {
    return showDialog(
      context: context,
      builder: (context) => SeriousConnectionActivationDialog(
        partnerName: partnerName,
        partnerPhoto: partnerPhoto,
        onConfirmStart: onConfirmStart,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      title: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFDE8EF),
            ),
            child: ClipOval(
              child: Image.network(
                partnerPhoto,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Icon(Icons.person_rounded, color: AppColors.primaryBurgundy, size: 36),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Begin Serious Exploration',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'The Nikah Roadmap is a sacred, structured journey to help both of you explore marriage readiness with clarity, calm, and mutual respect.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13.5,
              color: AppColors.mutedText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF4F6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF5D8E0)),
            ),
            child: Column(
              children: [
                _buildPoint('✓ Calm, self-paced progress without pressure'),
                const SizedBox(height: 6),
                _buildPoint('✓ Private answers are never shared'),
                const SizedBox(height: 6),
                _buildPoint('✓ Family & Wali involvement can be initiated anytime'),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Not Yet',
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
            onConfirmStart();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBurgundy,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          ),
          child: Text(
            'Start Nikah Roadmap',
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

  Widget _buildPoint(String text) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryBurgundy,
            ),
          ),
        ),
      ],
    );
  }
}
