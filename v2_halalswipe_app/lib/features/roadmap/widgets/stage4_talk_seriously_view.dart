import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../controller/roadmap_controller.dart';
import '../models/roadmap_model.dart';
import '../widgets/end_connection_dialog.dart';
import '../widgets/pause_roadmap_dialog.dart';
import 'compatibility_journey_card.dart';
import 'topic_questions_page.dart';

class Stage4TalkSeriouslyView extends StatefulWidget {
  final SeriousConnection connection;
  final RoadmapController controller;
  final VoidCallback onContinue;

  const Stage4TalkSeriouslyView({
    super.key,
    required this.connection,
    required this.controller,
    required this.onContinue,
  });

  @override
  State<Stage4TalkSeriouslyView> createState() => _Stage4TalkSeriouslyViewState();
}

class _Stage4TalkSeriouslyViewState extends State<Stage4TalkSeriouslyView> {
  Stage4Topic? _expandedTopic;
  int _journeyVersion = 0; // bump to refresh the compatibility journey card

  @override
  Widget build(BuildContext context) {
    final completedCount = widget.connection.completedTopicsCount;
    final allDone = widget.connection.areAll8TopicsCompleted;
    final hasRechecked = widget.connection.hasRecheckedCompatibility;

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
                const Icon(Icons.forum_rounded, color: AppColors.primaryBurgundy, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Stage 4 — Talk Seriously',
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
            '8 Premarital Conversations',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Explore these vital foundations in your ordinary chat. As you discuss each area, mark it completed or revisit it anytime.',
            style: GoogleFonts.inter(fontSize: 13.5, color: AppColors.mutedText, height: 1.45),
          ),
          const SizedBox(height: 16),

          // Progress Tracker Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$completedCount of 8 conversations completed',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBurgundy,
                      ),
                    ),
                    Text(
                      '${((completedCount / 8.0) * 100).toInt()}%',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBurgundy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: completedCount / 8.0,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFF1E6EA),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBurgundy),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          CompatibilityJourneyCard(
            key: ValueKey('journey_$_journeyVersion'),
            connectionId: widget.connection.connectionId,
          ),

          const SizedBox(height: 20),
          Text(
            'The 8 Premarital Topics',
            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.darkText),
          ),
          const SizedBox(height: 12),

          // List of exactly 8 topics
          ...Stage4Topic.values.map((topic) {
            final isCompleted = widget.connection.isTopicCompleted(topic);
            final isExpanded = _expandedTopic == topic;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isCompleted ? const Color(0xFFD1FAE5) : const Color(0xFFF1E6EA),
                  width: isCompleted ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        _expandedTopic = isExpanded ? null : topic;
                      });
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isCompleted ? const Color(0xFFECFDF5) : const Color(0xFFFDF0F3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isCompleted ? Icons.check_rounded : topic.icon,
                              color: isCompleted ? const Color(0xFF059669) : AppColors.primaryBurgundy,
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      topic.title,
                                      style: GoogleFonts.inter(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.darkText,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (isCompleted)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFECFDF5),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Completed',
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF059669),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  topic.description,
                                  maxLines: isExpanded ? null : 1,
                                  overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.mutedText),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              isCompleted ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                              color: isCompleted ? const Color(0xFF059669) : const Color(0xFFCBD5E1),
                            ),
                            onPressed: () async {
                              final res = await widget.controller.toggleTopicCompletion(widget.connection.connectionId, topic);
                              if (!context.mounted) return;
                              if (!res.success) showRoadmapResultSnackBar(context, res);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Azura Suggested Questions expandable drawer
                  if (isExpanded)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(color: Color(0xFFF1E6EA)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.auto_awesome, color: AppColors.rosePink, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                'Azura Thoughtful Questions for ${topic.title}',
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryBurgundy,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...topic.azuraSuggestedQuestions.map((q) => Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFDF7F9),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFF5E2E8)),
                                ),
                                child: Text(
                                  q,
                                  style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.darkText, height: 1.35),
                                ),
                              )),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final changed = await Navigator.of(context).push<bool>(
                                  MaterialPageRoute(
                                    builder: (_) => TopicQuestionsPage(
                                      connectionId: widget.connection.connectionId,
                                      topicKey: topic.name,
                                      title: topic.title,
                                    ),
                                  ),
                                );
                                if (changed == true && mounted) setState(() => _journeyVersion++);
                              },
                              icon: const Icon(Icons.edit_note_rounded, size: 18, color: Colors.white),
                              label: Text(
                                'Answer Guided Questions',
                                style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBurgundy,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final res = await widget.controller.toggleTopicCompletion(widget.connection.connectionId, topic);
                                if (!context.mounted) return;
                                if (!res.success) showRoadmapResultSnackBar(context, res);
                              },
                              icon: Icon(
                                isCompleted ? Icons.replay_rounded : Icons.check_rounded,
                                size: 16,
                                color: isCompleted ? AppColors.mutedText : const Color(0xFF059669),
                              ),
                              label: Text(
                                isCompleted ? 'Mark Topic as Incomplete' : 'Mark Conversation Completed',
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: isCompleted ? AppColors.mutedText : const Color(0xFF059669),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: isCompleted ? const Color(0xFFE2E8F0) : const Color(0xFFA7F3D0)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          }),

          const SizedBox(height: 18),

          // Compatibility Re-check / Marriage Checkpoint Access
          if (allDone) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFDF2F4), Color(0xFFFFF7F9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF5CCD7)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.stars_rounded, color: AppColors.primaryBurgundy, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'All 8 Topics Completed!',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryBurgundy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Alhamdulillah, you have discussed the core premarital pillars. You may now run a compatibility re-check to synthesize your shared insights before reviewing Stage 5.',
                    style: GoogleFonts.inter(fontSize: 13, color: AppColors.darkText, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  if (!hasRechecked)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final res = await widget.controller.recheckCompatibility(widget.connection.connectionId);
                          if (!context.mounted) return;
                          showRoadmapResultSnackBar(context, res);
                        },
                        icon: const Icon(Icons.sync_rounded, color: Colors.white, size: 18),
                        label: Text(
                          'Run Compatibility Re-Check',
                          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBurgundy,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 18),
                            const SizedBox(width: 6),
                            Text(
                              widget.connection.compatibilityScore != null
                                  ? 'Compatibility Updated: ${widget.connection.previousCompatibilityScore ?? 80}% → ${widget.connection.compatibilityScore}%'
                                  : 'Compatibility Re-Check Completed',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF10B981),
                              ),
                            ),
                          ],
                        ),
                        if (widget.connection.compatibilityExplanations.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ...widget.connection.compatibilityExplanations.map(
                            (exp) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '• $exp',
                                style: GoogleFonts.inter(fontSize: 12, color: AppColors.darkText),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

          // Main Action
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                if (allDone) {
                  if (!hasRechecked) {
                    await widget.controller.recheckCompatibility(widget.connection.connectionId);
                  }
                  final result = await widget.controller.advanceStage(
                    widget.connection.connectionId,
                    RoadmapStage.marriageCheckpoint,
                  );
                  if (!context.mounted) return;
                  showRoadmapResultSnackBar(context, result);
                  if (result.success && result.advancedToNextStage) {
                    widget.onContinue();
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Take your time to discuss all 8 topics in chat at your own pace!'),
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
                allDone ? 'Proceed to Stage 5: Marriage Checkpoint' : 'Continue Conversations in Chat',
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
