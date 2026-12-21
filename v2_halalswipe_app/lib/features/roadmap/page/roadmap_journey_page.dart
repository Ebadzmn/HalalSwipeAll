import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../controller/roadmap_controller.dart';
import '../models/roadmap_model.dart';
import '../widgets/end_connection_dialog.dart';
import '../widgets/pause_roadmap_dialog.dart';
import '../widgets/report_block_dialog.dart';
import '../widgets/stage1_match_view.dart';
import '../widgets/stage2_understand_view.dart';
import '../widgets/stage3_confirm_intent_view.dart';
import '../widgets/stage4_talk_seriously_view.dart';
import '../widgets/stage5_marriage_checkpoint_view.dart';
import '../widgets/stage6_involve_family_view.dart';
import '../widgets/stage7_nikah_view.dart';
import 'nikah_celebration_page.dart';

class RoadmapJourneyPage extends StatefulWidget {
  final String connectionId;

  const RoadmapJourneyPage({super.key, required this.connectionId});

  @override
  State<RoadmapJourneyPage> createState() => _RoadmapJourneyPageState();
}

class _RoadmapJourneyPageState extends State<RoadmapJourneyPage> {
  final RoadmapController _controller = RoadmapController();

  // Tab or Stage selector (null = Full 7-stage vertical journey overview; or 1-7 for specific stage view)
  int? _inspectedStageNumber;

  @override
  void initState() {
    super.initState();
    _controller.setActiveConnection(widget.connectionId);
  }

  @override
  void didUpdateWidget(covariant RoadmapJourneyPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.connectionId != widget.connectionId) {
      _controller.setActiveConnection(widget.connectionId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final connection = _controller.getConnection(widget.connectionId) ??
            _controller.activeConnection;

        if (connection == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Roadmap')),
            body: const Center(child: Text('No active serious connection found.')),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.warmCream,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.darkText, size: 20),
              onPressed: () {
                if (_inspectedStageNumber != null) {
                  setState(() => _inspectedStageNumber = null);
                } else {
                  Navigator.of(context).pop();
                }
              },
            ),
            title: Column(
              children: [
                Text(
                  'Nikah Roadmap',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                Text(
                  'Journey with ${connection.partnerName}',
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              // Chaperone / Wali quick indicator
              IconButton(
                icon: Icon(
                  Icons.shield_rounded,
                  color: connection.waliDetails != null ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                  size: 20,
                ),
                tooltip: connection.waliDetails != null ? 'Wali Chaperone Active' : 'Invite Wali Chaperone',
                onPressed: () {
                  _showWaliModal(context, connection);
                },
              ),
              // Safety Actions (Report / Block)
              IconButton(
                icon: const Icon(Icons.more_vert_rounded, color: AppColors.darkText, size: 22),
                onPressed: () => _showMoreActions(context, connection),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: connection.status == SeriousConnectionStatus.paused
              ? _buildPausedBanner(connection)
              : (_inspectedStageNumber != null
                  ? _buildSpecificStageView(connection)
                  : _buildFull7StageVerticalJourney(connection)),
        );
      },
    );
  }

  Widget _buildPausedBanner(SeriousConnection connection) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFFEF3C7),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.pause_rounded, size: 48, color: Color(0xFFD97706)),
            ),
            const SizedBox(height: 20),
            Text(
              'Roadmap Is Mindfully Paused',
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'You or ${connection.partnerName} have paused this journey for reflection. Your Amanah and matching priority remain completely unaffected.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 14, color: AppColors.mutedText, height: 1.45),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                final res = await _controller.resumeRoadmap(connection.connectionId);
                if (!context.mounted) return;
                if (!res.success) showRoadmapResultSnackBar(context, res);
              },
              icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
              label: const Text('Resume Roadmap', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBurgundy,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecificStageView(SeriousConnection connection) {
    final stageNum = _inspectedStageNumber!;
    switch (stageNum) {
      case 1:
        return Stage1MatchView(
          connection: connection,
          controller: _controller,
          onContinue: () => setState(() => _inspectedStageNumber = 2),
        );
      case 2:
        return Stage2UnderstandView(
          connection: connection,
          controller: _controller,
          onContinue: () => setState(() => _inspectedStageNumber = 3),
        );
      case 3:
        return Stage3ConfirmIntentView(
          connection: connection,
          controller: _controller,
          onContinue: () => setState(() => _inspectedStageNumber = 4),
        );
      case 4:
        return Stage4TalkSeriouslyView(
          connection: connection,
          controller: _controller,
          onContinue: () => setState(() => _inspectedStageNumber = 5),
        );
      case 5:
        return Stage5MarriageCheckpointView(
          connection: connection,
          controller: _controller,
          onContinue: () => setState(() => _inspectedStageNumber = 6),
        );
      case 6:
        return Stage6InvolveFamilyView(
          connection: connection,
          controller: _controller,
          onContinue: () => setState(() => _inspectedStageNumber = 7),
        );
      case 7:
        return Stage7NikahView(
          connection: connection,
          controller: _controller,
          onContinue: () => setState(() => _inspectedStageNumber = null),
        );
      default:
        return _buildFull7StageVerticalJourney(connection);
    }
  }

  Widget _buildFull7StageVerticalJourney(SeriousConnection connection) {
    return Column(
      children: [
        // Top Overview Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          color: Colors.white,
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFFDE8EF),
                    ),
                    child: ClipOval(
                      child: Image.network(
                        connection.partnerPhoto,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Center(
                          child: Icon(Icons.person_rounded, color: AppColors.primaryBurgundy, size: 28),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stage ${connection.currentStage.stageNumber} of 7 — ${connection.currentStage.title}',
                          style: GoogleFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBurgundy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          connection.currentStage == RoadmapStage.talkSeriously
                              ? '${connection.completedTopicsCount} of 8 pillars aligned'
                              : connection.currentStage.shortDescription,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE8EF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${(connection.overallProgress * 100).toInt()}%',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBurgundy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Multi-Day Pacing & Duration Strip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBF8F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF1E6EA)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.hourglass_top_rounded, size: 16, color: AppColors.primaryBurgundy),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Day ${connection.totalJourneyDays} of Journey • ${connection.daysInCurrentStage} ${connection.daysInCurrentStage == 1 ? "day" : "days"} in this stage',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF5E0B25),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _showTimelineMilestonesModal(context, connection),
                      child: Row(
                        children: [
                          Text(
                            'Milestones',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF8A1232),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(Icons.chevron_right_rounded, size: 14, color: Color(0xFF8A1232)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Dual-Readiness Status Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: connection.isMyStageApproved && connection.isPartnerStageApproved
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: connection.isMyStageApproved && connection.isPartnerStageApproved
                        ? const Color(0xFFA7F3D0)
                        : const Color(0xFFFDE68A),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      connection.isMyStageApproved && connection.isPartnerStageApproved
                          ? Icons.check_circle_rounded
                          : Icons.info_outline_rounded,
                      size: 16,
                      color: connection.isMyStageApproved && connection.isPartnerStageApproved
                          ? const Color(0xFF059669)
                          : const Color(0xFFD97706),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        connection.isMyStageApproved && connection.isPartnerStageApproved
                            ? 'Both aligned on this stage! Ready to progress.'
                            : connection.isMyStageApproved
                                ? 'You confirmed readiness • Waiting for ${connection.partnerName}'
                                : connection.isPartnerStageApproved
                                    ? '${connection.partnerName} is ready for next stage • Review when ready'
                                    : 'Take your time to reflect and discuss at your own pace.',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: connection.isMyStageApproved && connection.isPartnerStageApproved
                              ? const Color(0xFF065F46)
                              : const Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // If at Stage 7 (Nikah Stage), show a prominent animated celebration trigger banner
        if (connection.currentStage == RoadmapStage.moveTowardNikah)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: InkWell(
              onTap: () {
                NikahCelebrationPage.show(
                  context,
                  connection: connection,
                  onBackToJourney: () {
                    setState(() => _inspectedStageNumber = 7);
                  },
                );
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5A081C), Color(0xFF8A1232)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5A081C).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFFFD700),
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: Color(0xFF5A081C),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Nikah Journey Completed!',
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFD700), size: 16),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tap to view special Nikah celebration animation 🎉',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFFFFE4EC),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFFFD700), size: 15),
                  ],
                ),
              ),
            ),
          ),

        // Scrollable 7-Stage Timeline
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            itemCount: RoadmapStage.values.length,
            itemBuilder: (context, index) {
              final stage = RoadmapStage.values[index];
              return _buildStageTimelineTile(stage, connection, isLast: index == RoadmapStage.values.length - 1);
            },
          ),
        ),

        // Sticky Bottom Single Action Card
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFF1E6EA))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _inspectedStageNumber = connection.currentStage.stageNumber;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBurgundy,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      elevation: 2,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          connection.nextMeaningfulAction,
                          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStageTimelineTile(RoadmapStage stage, SeriousConnection connection, {required bool isLast}) {
    final currentStageNum = connection.currentStage.stageNumber;
    final isCompleted = stage.stageNumber < currentStageNum ||
        (stage == RoadmapStage.moveTowardNikah && connection.status == SeriousConnectionStatus.completed);
    final isCurrent = stage.stageNumber == currentStageNum;

    return InkWell(
      onTap: () {
        setState(() {
          _inspectedStageNumber = stage.stageNumber;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Node & Connecting Line
            SizedBox(
              width: 38,
              child: Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted
                          ? const Color(0xFF10B981)
                          : (isCurrent ? AppColors.primaryBurgundy : Colors.white),
                      border: Border.all(
                        color: isCompleted
                            ? const Color(0xFF10B981)
                            : (isCurrent ? AppColors.primaryBurgundy : const Color(0xFFCBD5E1)),
                        width: isCurrent ? 3 : 1.5,
                      ),
                      boxShadow: isCurrent
                          ? [
                              BoxShadow(
                                color: AppColors.primaryBurgundy.withValues(alpha: 0.28),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                          : Text(
                              '${stage.stageNumber}',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isCurrent ? Colors.white : const Color(0xFF94A3B8),
                              ),
                            ),
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: isCompleted ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Right Stage Content Card
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isCurrent
                        ? AppColors.primaryBurgundy.withValues(alpha: 0.35)
                        : const Color(0xFFF1E6EA),
                    width: isCurrent ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isCurrent ? 0.04 : 0.015),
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
                        Expanded(
                          child: Text(
                            stage.title,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                              color: isCurrent ? AppColors.primaryBurgundy : AppColors.darkText,
                            ),
                          ),
                        ),
                        if (isCurrent)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDE8EF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Current',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryBurgundy,
                              ),
                            ),
                          )
                        else if (isCompleted)
                          Text(
                            'Completed',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stage == RoadmapStage.talkSeriously
                          ? '${connection.completedTopicsCount} of 8 conversations finished'
                          : stage.shortDescription,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        color: AppColors.mutedText,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMoreActions(BuildContext context, SeriousConnection connection) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.pause_circle_outline_rounded, color: AppColors.primaryBurgundy),
                  title: const Text('Pause Roadmap Journey'),
                  subtitle: const Text('Take time to reflect without penalty'),
                  onTap: () {
                    Navigator.of(context).pop();
                    PauseRoadmapDialog.show(
                      context,
                      onConfirmPause: () => _controller.pauseRoadmap(connection.connectionId),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.family_restroom_rounded, color: AppColors.rosePink),
                  title: const Text('Invite Wali / Family Chaperone'),
                  subtitle: const Text('Wali can be involved at any stage'),
                  onTap: () {
                    Navigator.of(context).pop();
                    setState(() => _inspectedStageNumber = 6);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.close_rounded, color: Color(0xFFDC2626)),
                  title: const Text('End Connection Respectfully'),
                  subtitle: const Text('Closes the Roadmap with optional private reasons'),
                  onTap: () {
                    Navigator.of(context).pop();
                    EndConnectionDialog.show(
                      context,
                      onConfirmEnd: (reason) => _controller.endConnection(connection.connectionId, privateReason: reason),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.shield_outlined, color: Color(0xFFDC2626)),
                  title: const Text('Report or Block'),
                  subtitle: const Text('Immediate safety actions'),
                  onTap: () {
                    Navigator.of(context).pop();
                    ReportBlockDialog.show(
                      context,
                      userName: connection.partnerName,
                      onReport: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Report submitted for ${connection.partnerName}. Our moderation team is reviewing it.')),
                        );
                      },
                      onBlock: () {
                        _controller.endConnection(connection.connectionId, privateReason: 'Blocked user');
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showWaliModal(BuildContext context, SeriousConnection connection) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final wali = connection.waliDetails;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.shield_rounded, color: Color(0xFF10B981), size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Wali & Family Chaperone',
                      style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  wali != null
                      ? 'Wali Chaperone is active: ${wali.name} (${wali.relationship}). All communications remain transparent and protected under Islamic adab.'
                      : 'You can invite your Wali or family at ANY stage of your journey—you do not have to wait until Stage 6.',
                  style: GoogleFonts.inter(fontSize: 13, color: AppColors.mutedText, height: 1.4),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      setState(() => _inspectedStageNumber = 6);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBurgundy),
                    child: Text(
                      wali != null ? 'View Barakah Room Schedule' : 'Invite Wali Now',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTimelineMilestonesModal(BuildContext context, SeriousConnection connection) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDE8EF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.history_rounded, color: AppColors.primaryBurgundy, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Journey Timeline & Milestones',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
                              ),
                            ),
                            Text(
                              'Day ${connection.totalJourneyDays} of Connection with ${connection.partnerName}',
                              style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF7F9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF6E2E8)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.favorite_outline_rounded, color: Color(0xFF9E1B42), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Islamic marriage journeys progress naturally over days and weeks with Istikhara and deep family involvement.',
                            style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF701A33), height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Stage Milestones & Pace',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...RoadmapStage.values.map((stage) {
                    final isPast = stage.stageNumber < connection.currentStage.stageNumber;
                    final isCurrent = stage.stageNumber == connection.currentStage.stageNumber;
                    final milestone = connection.stageHistory.firstWhere(
                      (h) => h.stage == stage,
                      orElse: () => StageHistoryMilestone(
                        stage: stage,
                        title: stage.title,
                        startedAt: DateTime.now(),
                        daysSpent: isCurrent ? connection.daysInCurrentStage : 0,
                        isCompleted: isPast,
                      ),
                    );

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? const Color(0xFFFFF9FB)
                            : (isPast ? const Color(0xFFF9FBFA) : Colors.white),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isCurrent
                              ? const Color(0xFFF6CCD8)
                              : (isPast ? const Color(0xFFD1FAE5) : const Color(0xFFE2E8F0)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isPast
                                  ? const Color(0xFF10B981)
                                  : (isCurrent ? AppColors.primaryBurgundy : const Color(0xFFE2E8F0)),
                            ),
                            child: Center(
                              child: isPast
                                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                                  : Text(
                                      '${stage.stageNumber}',
                                      style: TextStyle(
                                        color: isCurrent ? Colors.white : const Color(0xFF64748B),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Stage ${stage.stageNumber}: ${stage.title}',
                                  style: GoogleFonts.inter(
                                    fontSize: 13.5,
                                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                                    color: isCurrent ? AppColors.primaryBurgundy : AppColors.darkText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isPast
                                      ? 'Completed • Spent ${milestone.daysSpent} ${milestone.daysSpent == 1 ? "day" : "days"}'
                                      : (isCurrent
                                          ? 'Currently Active • Day ${connection.daysInCurrentStage} in this stage'
                                          : 'Upcoming Milestone'),
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    color: isPast
                                        ? const Color(0xFF059669)
                                        : (isCurrent ? const Color(0xFFB45309) : AppColors.mutedText),
                                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

