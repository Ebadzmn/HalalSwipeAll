import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../controller/roadmap_controller.dart';
import '../models/roadmap_model.dart';
import '../widgets/end_connection_dialog.dart';
import '../widgets/pause_roadmap_dialog.dart';

class Stage5MarriageCheckpointView extends StatefulWidget {
  final SeriousConnection connection;
  final RoadmapController controller;
  final VoidCallback onContinue;

  const Stage5MarriageCheckpointView({
    super.key,
    required this.connection,
    required this.controller,
    required this.onContinue,
  });

  @override
  State<Stage5MarriageCheckpointView> createState() => _Stage5MarriageCheckpointViewState();
}

class _Stage5MarriageCheckpointViewState extends State<Stage5MarriageCheckpointView> {
  bool? _isReadyForFamily;
  final TextEditingController _reflectionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final reflection = widget.controller.getPrivateReflection(widget.connection.connectionId);
    _isReadyForFamily = reflection.isReadyForFamilyInvolvement ?? true;
    _reflectionController.text = reflection.privateNotes ?? '';
  }

  @override
  void dispose() {
    _reflectionController.dispose();
    super.dispose();
  }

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
              color: const Color(0xFFF3E8FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_outlined, color: Color(0xFF7E22CE), size: 16),
                const SizedBox(width: 6),
                Text(
                  'Stage 5 — Marriage Checkpoint',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF7E22CE),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Calm Premarital Review',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Reflect on your 8 completed conversations before involving your Wali and family. HalalSwipe never decides for you—clarity comes from your own sincere Istikhara and reflections.',
            style: GoogleFonts.inter(fontSize: 13.5, color: AppColors.mutedText, height: 1.45),
          ),
          const SizedBox(height: 20),

          // Checkpoint Matrix (4 Core Review Columns)
          _buildReviewCard(
            title: 'Strong Alignment',
            icon: Icons.check_circle_rounded,
            iconColor: const Color(0xFF10B981),
            bgColor: const Color(0xFFF0FDF4),
            items: [
              'Mutual priority on 5 daily prayers, halal financial income, and family modesty.',
              'Shared understanding of parental duties and honoring in-laws.',
              'Identical timeline aiming for Nikah within 6 months inshaAllah.',
            ],
          ),
          const SizedBox(height: 12),
          _buildReviewCard(
            title: 'Needs More Discussion',
            icon: Icons.lightbulb_outline_rounded,
            iconColor: const Color(0xFFD97706),
            bgColor: const Color(0xFFFFFBEB),
            items: [
              'Finalize exact preference for independent apartment vs. multi-family accommodation.',
              'Refine Mahr and wedding celebration budget with family.',
            ],
          ),
          const SizedBox(height: 12),
          _buildReviewCard(
            title: 'What Changed',
            icon: Icons.trending_up_rounded,
            iconColor: const Color(0xFF2563EB),
            bgColor: const Color(0xFFEFF6FF),
            items: [
              'Increased comfort discussing finances and conflict resolution directly.',
              'Mutual openness discovered regarding relocation flexibility.',
            ],
          ),
          const SizedBox(height: 12),
          _buildReviewCard(
            title: 'Conversations Completed',
            icon: Icons.task_alt_rounded,
            iconColor: AppColors.primaryBurgundy,
            bgColor: const Color(0xFFFDF2F4),
            items: [
              'All 8 topics reviewed: Deen, Children, Finances, Family, Living Arrangements, Career, Conflict, and Expectations.',
            ],
          ),

          const SizedBox(height: 24),

          // Private User Readiness Question
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF1E6EA)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lock_rounded, color: AppColors.primaryBurgundy, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Private Readiness Checkpoint',
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Your answer is strictly private and is never shown to the other user.',
                  style: GoogleFonts.inter(fontSize: 11.5, color: AppColors.mutedText),
                ),
                const SizedBox(height: 14),
                Text(
                  'Do you feel ready to involve your Wali / family and explore next steps?',
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setState(() => _isReadyForFamily = true);
                          _savePrivateCheckpoint();
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _isReadyForFamily == true ? const Color(0xFFF0FDF4) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _isReadyForFamily == true ? const Color(0xFF10B981) : const Color(0xFFCBD5E1),
                              width: _isReadyForFamily == true ? 1.5 : 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Yes, I Am Ready',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _isReadyForFamily == true ? const Color(0xFF15803D) : AppColors.darkText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setState(() => _isReadyForFamily = false);
                          _savePrivateCheckpoint();
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _isReadyForFamily == false ? const Color(0xFFFFFBEB) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _isReadyForFamily == false ? const Color(0xFFD97706) : const Color(0xFFCBD5E1),
                              width: _isReadyForFamily == false ? 1.5 : 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Need More Time',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _isReadyForFamily == false ? const Color(0xFFB45309) : AppColors.darkText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Private Personal Reflection (Optional)',
                  style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.darkText),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _reflectionController,
                  onChanged: (_) => _savePrivateCheckpoint(),
                  maxLines: 2,
                  style: GoogleFonts.inter(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Record thoughts from your Istikhara or personal notes...',
                    hintStyle: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF94A3B8)),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Barakah Room Invitation Banner (surfaced if ready)
          if (_isReadyForFamily == true)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5E0B25), Color(0xFF8C1436)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF5E0B25).withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.family_restroom_rounded, color: Color(0xFFFAD1DD), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Barakah Room Invitation',
                        style: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Both users have indicated readiness. You can now transition to Stage 6 to invite your Wali, schedule an introduction, and hold a chaperoned video meeting in the Barakah Room.',
                    style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFFF7E6EB), height: 1.4),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 24),

          // Main Submit
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                final saveResult = await _savePrivateCheckpoint();
                if (!context.mounted) return;
                if (!saveResult.success) {
                  showRoadmapResultSnackBar(context, saveResult);
                  return;
                }
                if (_isReadyForFamily == true) {
                  final result = await widget.controller.advanceStage(
                    widget.connection.connectionId,
                    RoadmapStage.involveFamily,
                  );
                  if (!context.mounted) return;
                  showRoadmapResultSnackBar(context, result);
                  if (result.success && result.advancedToNextStage) {
                    widget.onContinue();
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Take all the time you need. Progression will wait for you.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBurgundy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: Text(
                _isReadyForFamily == true
                    ? 'Proceed to Stage 6: Involve Family'
                    : 'Save Reflection & Take Time',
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
                    onConfirmPause: () => widget.controller.pauseRoadmap(widget.connection.connectionId),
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
                    onConfirmEnd: (reason) => widget.controller.endConnection(widget.connection.connectionId, privateReason: reason),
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

  Future<RoadmapActionResult> _savePrivateCheckpoint() async {
    final res = await widget.controller.submitPrivateCheckpoint(
      widget.connection.connectionId,
      isReady: _isReadyForFamily ?? false,
      reflectionNote: _reflectionController.text.trim(),
    );
    if (mounted && !res.success) {
      showRoadmapResultSnackBar(context, res);
    }
    return res;
  }

  Widget _buildReviewCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required List<String> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1E6EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: TextStyle(color: iconColor, fontWeight: FontWeight.bold)),
                    Expanded(
                      child: Text(
                        item,
                        style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.mutedText, height: 1.35),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
