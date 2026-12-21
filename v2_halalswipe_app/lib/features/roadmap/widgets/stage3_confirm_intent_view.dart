import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../controller/roadmap_controller.dart';
import '../models/roadmap_model.dart';
import '../widgets/end_connection_dialog.dart';
import '../widgets/pause_roadmap_dialog.dart';

class Stage3ConfirmIntentView extends StatefulWidget {
  final SeriousConnection connection;
  final RoadmapController controller;
  final VoidCallback onContinue;

  const Stage3ConfirmIntentView({
    super.key,
    required this.connection,
    required this.controller,
    required this.onContinue,
  });

  @override
  State<Stage3ConfirmIntentView> createState() => _Stage3ConfirmIntentViewState();
}

class _Stage3ConfirmIntentViewState extends State<Stage3ConfirmIntentView> {
  late NikahTimeline _selectedTimeline;
  late String _intentChoice;

  @override
  void initState() {
    super.initState();
    final reflection = widget.controller.getPrivateReflection(widget.connection.connectionId);
    _selectedTimeline = reflection.myTimeline ?? NikahTimeline.within6Months;
    _intentChoice = reflection.myIntentAnswer ?? 'continue';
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
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.handshake_rounded, color: Color(0xFF1D4ED8), size: 16),
                const SizedBox(width: 6),
                Text(
                  'Stage 3 — Confirm Intent',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1D4ED8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Confirm Mutual Seriousness',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Confirm that both of you are still actively seeking marriage and aligned on timelines before delving into the 8 core pillars.',
            style: GoogleFonts.inter(fontSize: 13.5, color: AppColors.mutedText, height: 1.45),
          ),
          const SizedBox(height: 20),

          // Private & Separate Notice
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.privacy_tip_outlined, color: Color(0xFF64748B), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your Ready for Nikah timeline remains completely distinct from the Marriage Intent Verified badge and is kept private.',
                    style: GoogleFonts.inter(fontSize: 11.5, color: const Color(0xFF475569), height: 1.35),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text(
            'Your Ready for Nikah Timeline',
            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.darkText),
          ),
          const SizedBox(height: 10),

          ...NikahTimeline.values.map((timeline) {
            final isSelected = _selectedTimeline == timeline;
            return InkWell(
              onTap: () {
                setState(() => _selectedTimeline = timeline);
                _savePrivateIntent();
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFDF2F4) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryBurgundy : const Color(0xFFF1E6EA),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: isSelected ? AppColors.primaryBurgundy : const Color(0xFFCBD5E1),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            timeline.title,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? AppColors.primaryBurgundy : AppColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            timeline.description,
                            style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 20),
          Text(
            'Do you still feel this connection is worth exploring seriously?',
            style: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.darkText),
          ),
          const SizedBox(height: 10),

          _buildIntentOption(
            value: 'continue',
            title: 'Yes, continue',
            subtitle: 'I want to proceed to the 8 core marriage topics in Stage 4.',
            icon: Icons.check_circle_rounded,
            activeColor: const Color(0xFF10B981),
          ),
          _buildIntentOption(
            value: 'need_more_time',
            title: 'I need more time',
            subtitle: 'Take a brief pause without affecting reputation or Amanah score.',
            icon: Icons.schedule_rounded,
            activeColor: const Color(0xFFF59E0B),
          ),
          _buildIntentOption(
            value: 'not_aligned',
            title: 'I don\'t think we\'re aligned',
            subtitle: 'Optionally conclude the connection peacefully with private feedback.',
            icon: Icons.not_interested_rounded,
            activeColor: const Color(0xFFEF4444),
          ),

          const SizedBox(height: 24),

          // Main Submit
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                final saveResult = await _savePrivateIntent();
                if (!context.mounted) return;
                if (!saveResult.success) {
                  showRoadmapResultSnackBar(context, saveResult);
                  return;
                }
                if (_intentChoice == 'continue') {
                  final result = await widget.controller.advanceStage(
                    widget.connection.connectionId,
                    RoadmapStage.talkSeriously,
                  );
                  if (!context.mounted) return;
                  showRoadmapResultSnackBar(context, result);
                  if (result.success && result.advancedToNextStage) {
                    widget.onContinue();
                  }
                } else if (_intentChoice == 'need_more_time') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No rush at all. Proceed when both of you feel ready!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else {
                  EndConnectionDialog.show(
                    context,
                    onConfirmEnd: (reason) => widget.controller.endConnection(widget.connection.connectionId, privateReason: reason),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBurgundy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: Text(
                _intentChoice == 'continue'
                    ? 'Confirm & Continue to Stage 4'
                    : _intentChoice == 'need_more_time'
                        ? 'Save & Take More Time'
                        : 'Review Ending Connection',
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

  Future<RoadmapActionResult> _savePrivateIntent() async {
    final res = await widget.controller.submitPrivateIntent(
      widget.connection.connectionId,
      timeline: _selectedTimeline,
      intentAnswer: _intentChoice,
    );
    if (mounted && !res.success) {
      showRoadmapResultSnackBar(context, res);
    }
    return res;
  }

  Widget _buildIntentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = _intentChoice == value;
    return InkWell(
      onTap: () {
        setState(() => _intentChoice = value);
        _savePrivateIntent();
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFF1E6EA),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? activeColor : const Color(0xFF94A3B8), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? activeColor : AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
