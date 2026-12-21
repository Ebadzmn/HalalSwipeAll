import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../controller/roadmap_controller.dart';
import '../models/roadmap_model.dart';
import '../widgets/end_connection_dialog.dart';
import '../widgets/pause_roadmap_dialog.dart';

class Stage1MatchView extends StatelessWidget {
  final SeriousConnection connection;
  final RoadmapController controller;
  final VoidCallback onContinue;

  const Stage1MatchView({
    super.key,
    required this.connection,
    required this.controller,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final categories = const [
      MatchingCategoryScore(
        name: 'Deen & Practice',
        alignmentScore: '96% Strong Alignment',
        note: 'Both committed to 5 daily prayers, regular Quran recitation, and seeking Islamic knowledge.',
        icon: Icons.mosque_rounded,
      ),
      MatchingCategoryScore(
        name: 'Family & Children',
        alignmentScore: '92% Strong Alignment',
        note: 'Both value close ties with parents, respectful in-law boundaries, and Islamic schooling.',
        icon: Icons.family_restroom_rounded,
      ),
      MatchingCategoryScore(
        name: 'Lifestyle & Modesty',
        alignmentScore: '94% High Harmony',
        note: 'Shared priority for halal food, modest social circles, and productive balanced weekends.',
        icon: Icons.spa_rounded,
      ),
      MatchingCategoryScore(
        name: 'Marriage Expectations',
        alignmentScore: '89% Complementary',
        note: 'Shared vision for building a serene, barakah-filled household based on mutual mawaddah.',
        icon: Icons.favorite_border_rounded,
      ),
      MatchingCategoryScore(
        name: 'Communication',
        alignmentScore: '91% Calm & Direct',
        note: 'Preference for mature, constructive discussion during disagreement without emotional stonewalling.',
        icon: Icons.forum_rounded,
      ),
    ];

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
              color: const Color(0xFFFDE8EF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stars_rounded, color: AppColors.primaryBurgundy, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Stage 1 — Match',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBurgundy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Starting Your Serious Journey',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Review your compatibility foundation across 5 essential categories before taking the next deliberate step.',
            style: GoogleFonts.inter(fontSize: 13.5, color: AppColors.mutedText, height: 1.45),
          ),
          const SizedBox(height: 18),

          // "Why You Should Talk" Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5E0B25), Color(0xFF7A0F2B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF5E0B25).withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: Color(0xFFF9D2DE), size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Why You Should Talk',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Your profiles reflect harmonious Islamic values, identical marriage timelines (Within 6 Months), and a shared desire for early Wali chaperoning. This offers an ideal, respectful foundation for premarital clarity.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: const Color(0xFFF9EEF1),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          Text(
            '5 Core Matching Categories',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 12),

          ...categories.map((cat) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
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
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF0F3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(cat.icon, color: AppColors.primaryBurgundy, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              cat.name,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0FDF4),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                cat.alignmentScore,
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF15803D),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cat.note,
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            color: AppColors.mutedText,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 14),

          // Smart Conversation Starters (Azura suggestions)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF9FA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF5DCE2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded, color: AppColors.rosePink, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Smart Conversation Starters (Azura)',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBurgundy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildStarter('“What values did your family prioritize most while growing up?”'),
                const SizedBox(height: 6),
                _buildStarter('“How do you envision building daily tranquility into married life?”'),
                const SizedBox(height: 6),
                _buildStarter('“What is a non-negotiable principle for you when planning a family?”'),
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
                final result = await controller.advanceStage(connection.connectionId, RoadmapStage.understand);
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
                'Continue to Stage 2: Understand',
                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 12),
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

  Widget _buildStarter(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF1E6EA)),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(fontSize: 12.5, fontStyle: FontStyle.italic, color: AppColors.darkText),
      ),
    );
  }
}
