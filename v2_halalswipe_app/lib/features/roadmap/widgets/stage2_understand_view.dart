import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../controller/roadmap_controller.dart';
import '../models/roadmap_model.dart';
import '../widgets/end_connection_dialog.dart';
import '../widgets/pause_roadmap_dialog.dart';

class Stage2UnderstandView extends StatelessWidget {
  final SeriousConnection connection;
  final RoadmapController controller;
  final VoidCallback onContinue;

  const Stage2UnderstandView({
    super.key,
    required this.connection,
    required this.controller,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.explore_outlined, color: Color(0xFFB45309), size: 16),
                const SizedBox(width: 6),
                Text(
                  'Stage 2 — Understand',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFB45309),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Understand Values & Focus Areas',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'A calm reflection on your strengths and areas worth discussing further. All insights are framed objectively without judgment.',
            style: GoogleFonts.inter(fontSize: 13.5, color: AppColors.mutedText, height: 1.45),
          ),
          const SizedBox(height: 20),

          // Major Alignment Strengths
          _buildSectionHeader(
            title: 'Major Alignment Strengths',
            icon: Icons.check_circle_rounded,
            iconColor: const Color(0xFF10B981),
          ),
          const SizedBox(height: 10),
          _buildInsightCard(
            title: 'Shared Faith Foundations',
            description: 'You both place regular Salah, halal sustenance, and modest social conduct as the core foundation of your household.',
            tag: 'Strong Synergy',
            isPositive: true,
          ),
          _buildInsightCard(
            title: 'Family Involvement Timing',
            description: 'Both of you prioritize transparent family and Wali chaperoning early in the premarital exploration process.',
            tag: 'Aligned Timing',
            isPositive: true,
          ),
          _buildInsightCard(
            title: 'Commitment to Growth',
            description: 'Both profiles express a deep desire to learn Islamic marriage ethics, attend halaqas together, and read Tafseer.',
            tag: 'Shared Aspiration',
            isPositive: true,
          ),

          const SizedBox(height: 20),

          // Areas Worth Discussing Further
          _buildSectionHeader(
            title: 'Areas Worth Discussing Further',
            icon: Icons.chat_bubble_outline_rounded,
            iconColor: const Color(0xFFD97706),
          ),
          const SizedBox(height: 10),
          _buildInsightCard(
            title: 'Living Arrangements & Relocation',
            description: 'One profile expresses a preference for living close to parents in town, while the other is open to relocation within country. A calm discussion on long-term proximity will bring clarity.',
            tag: 'Worth Exploring',
            isPositive: false,
          ),
          _buildInsightCard(
            title: 'Household Financial Division',
            description: 'Both hold healthy financial savings, but discussing budgeting preferences, Mahr expectations, and joint planning early avoids ambiguity.',
            tag: 'Open Topic',
            isPositive: false,
          ),

          const SizedBox(height: 20),

          // Azura Guidance Note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9FB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.auto_awesome, color: AppColors.primaryBurgundy, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Azura helps you ask the right questions with neutral, supportive prompts. You make every marriage decision on your own terms.',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: AppColors.mutedText,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Action Buttons
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                final result = await controller.advanceStage(connection.connectionId, RoadmapStage.confirmIntent);
                if (!context.mounted) return;
                showRoadmapResultSnackBar(context, result);
                if (result.success && result.advancedToNextStage) {
                  onContinue();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBurgundy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: Text(
                'Continue to Stage 3: Confirm Intent',
                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Take your time! Progression pauses until you are ready.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: Text(
                'I Need More Time to Reflect',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkText),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () {
                  PauseRoadmapDialog.show(
                    context,
                    onConfirmPause: () => controller.pauseRoadmap(connection.connectionId),
                  );
                },
                child: Text(
                  'Pause Journey',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.mutedText),
                ),
              ),
              const Text(' • ', style: TextStyle(color: Color(0xFFCBD5E1))),
              TextButton(
                onPressed: () {
                  EndConnectionDialog.show(
                    context,
                    onConfirmEnd: (reason) => controller.endConnection(connection.connectionId, privateReason: reason),
                  );
                },
                child: Text(
                  'End Connection',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFFDC2626)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    required Color iconColor,
  }) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 19),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.darkText),
        ),
      ],
    );
  }

  Widget _buildInsightCard({
    required String title,
    required String description,
    required String tag,
    required bool isPositive,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1E6EA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isPositive ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tag,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isPositive ? const Color(0xFF15803D) : const Color(0xFFB45309),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.mutedText, height: 1.4),
          ),
        ],
      ),
    );
  }
}
