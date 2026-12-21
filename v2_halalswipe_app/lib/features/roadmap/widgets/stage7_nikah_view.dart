import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../../profile_setup/controller/profile_setup_controller.dart';
import '../controller/roadmap_controller.dart';
import '../models/roadmap_model.dart';
import '../page/nikah_celebration_page.dart';
import '../widgets/end_connection_dialog.dart';
import '../widgets/pause_roadmap_dialog.dart';

class Stage7NikahView extends StatefulWidget {
  final SeriousConnection connection;
  final RoadmapController controller;
  final VoidCallback onContinue;

  const Stage7NikahView({
    super.key,
    required this.connection,
    required this.controller,
    required this.onContinue,
  });

  @override
  State<Stage7NikahView> createState() => _Stage7NikahViewState();
}

class _Stage7NikahViewState extends State<Stage7NikahView> {
  bool _foundMyPerson = true;
  bool _shareSuccessStory = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        NikahCelebrationPage.show(
          context,
          connection: widget.connection,
        );
      }
    });
  }

  final List<Map<String, String>> _checklistItems = [
    {
      'id': 'mahr',
      'title': 'Finalize Mahr & Marriage Contract Conditions',
      'desc': 'Document agreed Mahr amount and any mutually agreed premarital clauses.',
    },
    {
      'id': 'legal',
      'title': 'Legal Marriage License & Jurisdiction Formalities',
      'desc': 'Obtain state/civil marriage license prerequisites and certified identification.',
    },
    {
      'id': 'officiant',
      'title': 'Engage Islamic Officiant (Imam / Qadi) & 2 Witnesses',
      'desc': 'Confirm religious ceremony appointment with legitimate Islamic officiant and two just adult Muslim witnesses.',
    },
    {
      'id': 'walimah',
      'title': 'Plan Sunnah Walimah Celebration',
      'desc': 'Organize wedding feast adhering to modesty, hospitality, and family warmth.',
    },
    {
      'id': 'premarital_counseling',
      'title': 'Premarital Counseling or Workshop (Optional)',
      'desc': 'Participate in premarital education workshops recommended by reputable local scholars.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Completion Ribbon with Celebration Tap
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF52091F), Color(0xFF7A0F2B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF52091F).withValues(alpha: 0.25),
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
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFDE8EF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_rounded, color: AppColors.primaryBurgundy, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Roadmap Completed',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Stage 7 of 7 — Move Toward Nikah',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFFF9D1DC),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Alhamdulillah! You have thoroughly explored mutual compatibility across all 7 stages with intentionality and respect.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: const Color(0xFFFCE7EE),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                // Button to Re-trigger Celebration Animation
                InkWell(
                  onTap: () {
                    NikahCelebrationPage.show(
                      context,
                      connection: widget.connection,
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFFD700), width: 1.2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFD700), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'View Nikah Celebration Animation 🎉',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFFE082),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // CRITICAL RELIGIOUS & LEGAL DISCLAIMER
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, color: Color(0xFFD97706), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Important Notice Regarding Nikah',
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF92400E),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'HalalSwipe does NOT perform the Nikah. Your Nikah takes place outside of HalalSwipe in accordance with your local Islamic scholar, valid Wali consent, two upright witnesses, and applicable legal requirements.',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF78350F),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Real-World Next-Steps Checklist
          Text(
            'Real-World Next-Step Checklist',
            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.darkText),
          ),
          const SizedBox(height: 6),
          Text(
            'Organize your physical, religious, and legal preparations outside the app.',
            style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.mutedText),
          ),
          const SizedBox(height: 12),

          ..._checklistItems.map((item) {
            final isDone = widget.connection.completedNikahTasks.contains(item['id']);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDone ? const Color(0xFFBBF7D0) : const Color(0xFFF1E6EA),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: Icon(
                      isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                      color: isDone ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1),
                      size: 22,
                    ),
                    onPressed: () {
                      widget.controller.toggleNikahTask(widget.connection.connectionId, item['id']!);
                    },
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title']!,
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isDone ? const Color(0xFF166534) : AppColors.darkText,
                            decoration: isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item['desc']!,
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 18),

          // Privacy & Found My Person Settings
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF1E6EA)),
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: AppColors.primaryBurgundy,
                    title: Text(
                      'Private "Found My Person" Status',
                      style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.darkText),
                    ),
                    subtitle: Text(
                      'Privately hides your profile from discovery while preserving this chat history.',
                      style: GoogleFonts.inter(fontSize: 11.5, color: AppColors.mutedText),
                    ),
                    value: _foundMyPerson,
                    onChanged: (val) async {
                      final prev = _foundMyPerson;
                      setState(() => _foundMyPerson = val);
                      final ok = await ProfileSetupController().updatePrivacySettings(
                        isDiscoveryVisible: !val,
                      );
                      if (!context.mounted) return;
                      if (!ok) {
                        setState(() => _foundMyPerson = prev);
                        showRoadmapResultSnackBar(
                          context,
                          const RoadmapActionResult(
                            success: false,
                            message: 'Failed to update discovery visibility.',
                          ),
                        );
                      } else {
                        showRoadmapResultSnackBar(
                          context,
                          RoadmapActionResult(
                            success: true,
                            advancedToNextStage: true,
                            message: val
                                ? 'Profile hidden from discovery while preserving chat.'
                                : 'Profile is visible in discovery again.',
                          ),
                        );
                      }
                    },
                  ),
                  const Divider(color: Color(0xFFF1E6EA)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: AppColors.primaryBurgundy,
                    title: Text(
                      'Share Success Story (Explicit Opt-In)',
                      style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.darkText),
                    ),
                    subtitle: Text(
                      'Only with mutual consent will your anonymous testimonial inspire the community.',
                      style: GoogleFonts.inter(fontSize: 11.5, color: AppColors.mutedText),
                    ),
                    value: _shareSuccessStory,
                    onChanged: (val) => setState(() => _shareSuccessStory = val),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Done Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('May Allah bless your union with endless barakah and tranquility.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBurgundy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: Text(
                'Return to Messages',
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
}
