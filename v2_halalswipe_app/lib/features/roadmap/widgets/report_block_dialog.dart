import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';

class ReportBlockDialog extends StatelessWidget {
  final String userName;
  final VoidCallback onReport;
  final VoidCallback onBlock;

  const ReportBlockDialog({
    super.key,
    required this.userName,
    required this.onReport,
    required this.onBlock,
  });

  static Future<void> show(
    BuildContext context, {
    required String userName,
    required VoidCallback onReport,
    required VoidCallback onBlock,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => ReportBlockDialog(
        userName: userName,
        onReport: onReport,
        onBlock: onBlock,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.security_rounded, color: AppColors.primaryBurgundy, size: 24),
                const SizedBox(width: 10),
                Text(
                  'Safety & Protection',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Your safety and dignity are paramount. These actions are immediately available at every stage of the Roadmap and are handled with strict privacy.',
              style: GoogleFonts.inter(fontSize: 13.5, color: AppColors.mutedText, height: 1.4),
            ),
            const SizedBox(height: 20),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFF1E6EA)),
              ),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF2F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.flag_outlined, color: Color(0xFFDC2626), size: 20),
              ),
              title: Text(
                'Report $userName',
                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFFDC2626)),
              ),
              subtitle: Text(
                'Report inappropriate behavior, un-halal conduct, or harassment directly to HalalSwipe moderators.',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
              ),
              onTap: () {
                Navigator.of(context).pop();
                onReport();
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFF1E6EA)),
              ),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.block_rounded, color: Color(0xFF374151), size: 20),
              ),
              title: Text(
                'Block $userName',
                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
              ),
              subtitle: Text(
                'Immediately prevent any future contact or profile views between both accounts.',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
              ),
              onTap: () {
                Navigator.of(context).pop();
                onBlock();
              },
            ),
          ],
        ),
      ),
    );
  }
}
