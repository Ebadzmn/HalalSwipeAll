import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/app_colors.dart';
import '../../messages/page/messages_page.dart';
import '../../messages/page/video_call_page.dart';
import '../controller/roadmap_controller.dart';
import '../models/roadmap_model.dart';
import '../widgets/end_connection_dialog.dart';
import '../widgets/pause_roadmap_dialog.dart';

class Stage6InvolveFamilyView extends StatefulWidget {
  final SeriousConnection connection;
  final RoadmapController controller;
  final VoidCallback onContinue;

  const Stage6InvolveFamilyView({
    super.key,
    required this.connection,
    required this.controller,
    required this.onContinue,
  });

  @override
  State<Stage6InvolveFamilyView> createState() => _Stage6InvolveFamilyViewState();
}

class _Stage6InvolveFamilyViewState extends State<Stage6InvolveFamilyView> {
  int _activeStepIndex = 0; // 0 to 4 (exact 5 steps)

  final _waliNameController = TextEditingController();
  final _waliRelationController = TextEditingController(text: 'Father');
  final _waliEmailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.connection.waliDetails != null) {
      _waliNameController.text = widget.connection.waliDetails!.name;
      _waliRelationController.text = widget.connection.waliDetails!.relationship;
    }
    if (widget.connection.waliDetails != null && widget.connection.barakahMeeting == null) {
      _activeStepIndex = 1;
    } else if (widget.connection.barakahMeeting != null) {
      _activeStepIndex = 2;
    }
  }

  @override
  void dispose() {
    _waliNameController.dispose();
    _waliRelationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wali = widget.connection.waliDetails;
    final meeting = widget.connection.barakahMeeting;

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
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.groups_rounded, color: Color(0xFF0284C7), size: 16),
                const SizedBox(width: 6),
                Text(
                  'Stage 6 — Involve Family (Barakah Room)',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0284C7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Barakah Room: 5-Step Family Flow',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Structured, halal family and Wali involvement. Follow these 5 steps to conduct a respectful, chaperoned meeting.',
            style: GoogleFonts.inter(fontSize: 13.5, color: AppColors.mutedText, height: 1.45),
          ),
          const SizedBox(height: 18),

          // 5-Step Progress Indicators
          Row(
            children: List.generate(5, (index) {
              final isCompleted = _isStepDone(index, wali, meeting);
              final isCurrent = index == _activeStepIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => setState(() => _activeStepIndex = index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    height: 6,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFF10B981)
                          : (isCurrent ? AppColors.primaryBurgundy : const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Step ${_activeStepIndex + 1} of 5: ${_getStepTitle(_activeStepIndex)}',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryBurgundy,
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Active Step Card
          _buildActiveStepCard(wali, meeting),

          const SizedBox(height: 24),

          // Next Stage Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                final result = await widget.controller.advanceStage(
                  widget.connection.connectionId,
                  RoadmapStage.moveTowardNikah,
                );
                if (!context.mounted) return;
                showRoadmapResultSnackBar(context, result);
                if (result.success && result.advancedToNextStage) {
                  widget.onContinue();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBurgundy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: Text(
                'Complete Stage 6 & Move Toward Nikah',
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

  bool _isStepDone(int step, WaliInvitationDetails? wali, BarakahRoomMeeting? meeting) {
    if (step == 0) return wali != null;
    if (step == 1) return meeting != null;
    if (step == 2) return meeting != null;
    return false;
  }

  String _getStepTitle(int step) {
    switch (step) {
      case 0:
        return 'Invite Wali / Family';
      case 1:
        return 'Schedule + Reminders';
      case 2:
        return 'Azura Family Meeting Guide';
      case 3:
        return 'In-App Group Video';
      case 4:
        return 'Next-Step Checklist';
      default:
        return '';
    }
  }

  Widget _buildActiveStepCard(WaliInvitationDetails? wali, BarakahRoomMeeting? meeting) {
    switch (_activeStepIndex) {
      case 0:
        return _buildStep1InviteWali(wali);
      case 1:
        return _buildStep2Schedule(meeting);
      case 2:
        return _buildStep3MeetingGuide();
      case 3:
        return _buildStep4GroupVideo(meeting);
      case 4:
        return _buildStep5FamilyChecklist();
      default:
        return const SizedBox.shrink();
    }
  }

  // Step 1: Invite Wali / Family
  Widget _buildStep1InviteWali(WaliInvitationDetails? wali) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
          Text(
            '1. Invite Wali or Family Chaperone',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.darkText),
          ),
          const SizedBox(height: 6),
          Text(
            'Important: HalalSwipe protects phone numbers. Registered phone numbers are never displayed to other users.',
            style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
          ),
          const SizedBox(height: 16),
          if (wali != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A), size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${wali.name} (${wali.relationship})',
                          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF166534)),
                        ),
                        Text(
                          'Saved. The invite email is sent when you schedule the meeting.',
                          style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF15803D)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ] else ...[
            TextField(
              controller: _waliNameController,
              decoration: InputDecoration(
                labelText: 'Wali / Family Member Name',
                hintText: 'e.g. Tariq Rahman',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _waliRelationController,
              decoration: InputDecoration(
                labelText: 'Relationship',
                hintText: 'Father, Brother, Guardian, etc.',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _waliEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Wali Email Address (for Video Invite)',
                hintText: 'wali@example.com',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final name = _waliNameController.text.trim();
                  final rel = _waliRelationController.text.trim();
                  if (name.isNotEmpty) {
                    widget.controller.inviteWaliOrFamily(
                      widget.connection.connectionId,
                      name: name,
                      relationship: rel.isNotEmpty ? rel : 'Father',
                    );
                    setState(() => _activeStepIndex = 1);
                  }
                },
                icon: const Icon(Icons.send_rounded, size: 16, color: Colors.white),
                label: const Text('Connect Wali Chaperone', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBurgundy),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => setState(() => _activeStepIndex = 1),
              child: const Text('Skip to Scheduling →'),
            ),
          ),
        ],
      ),
    );
  }

  // Step 2: Schedule + Reminders
  Widget _buildStep2Schedule(BarakahRoomMeeting? meeting) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1E6EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '2. Schedule + Reminders',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.darkText),
          ),
          const SizedBox(height: 6),
          Text(
            'Pick a convenient time for both sides and your Wali. Both of you get reminders 24 hours and 1 hour before; the Wali gets the invite and reminders by email (no app needed).',
            style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.mutedText),
          ),
          const SizedBox(height: 16),
          if (meeting != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_month_rounded, color: Color(0xFF2563EB), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Meeting Scheduled',
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1D4ED8)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Time: ${_formatMeetingTime(meeting.scheduledAt)} (InshaAllah)\n'
                    'Chaperone: ${meeting.chaperoneName}\n'
                    'Wali: ${!meeting.isWaliInvited ? 'No email invite sent' : meeting.isWaliAccepted ? 'Verified & joined the invite' : 'Invite sent, waiting for Wali to verify'}\n'
                    'Agenda: ${meeting.agendaNote}',
                    style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF1E3A8A), height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Cancel this meeting?'),
                            content: const Text('Your partner will be notified, and you can pick a new time.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
                              TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cancel meeting')),
                            ],
                          ),
                        );
                        if (confirm != true || !context.mounted) return;
                        final res = await widget.controller.cancelBarakahMeeting(widget.connection.connectionId);
                        if (!context.mounted) return;
                        showRoadmapResultSnackBar(context, res);
                        if (res.success) setState(() {});
                      },
                      icon: const Icon(Icons.event_busy_rounded, size: 16, color: Color(0xFFB91C1C)),
                      label: const Text('Cancel / Reschedule', style: TextStyle(color: Color(0xFFB91C1C), fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE2E8F0))),
              leading: const Icon(Icons.schedule_rounded, color: AppColors.primaryBurgundy),
              title: const Text('Suggested Time: This Friday at 8:00 PM'),
              subtitle: const Text('Tap to confirm slot with Wali notification'),
              trailing: const Icon(Icons.check_circle_outline_rounded),
              onTap: () async {
                final res = await widget.controller.scheduleBarakahMeeting(
                  widget.connection.connectionId,
                  scheduledTime: _nextFridayEvening(),
                  chaperoneName: widget.connection.waliDetails?.name ?? 'Father',
                  waliEmail: _waliEmailController.text.trim(),
                );
                if (!context.mounted) return;
                showRoadmapResultSnackBar(context, res);
                if (res.success) {
                  setState(() => _activeStepIndex = 2);
                }
              },
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final now = DateTime.now();
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: now.add(const Duration(days: 1)),
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 90)),
                  );
                  if (pickedDate == null || !context.mounted) return;
                  final pickedTime = await showTimePicker(
                    context: context,
                    initialTime: const TimeOfDay(hour: 20, minute: 0),
                  );
                  if (pickedTime == null || !context.mounted) return;
                  final scheduled = DateTime(
                    pickedDate.year,
                    pickedDate.month,
                    pickedDate.day,
                    pickedTime.hour,
                    pickedTime.minute,
                  );
                  final res = await widget.controller.scheduleBarakahMeeting(
                    widget.connection.connectionId,
                    scheduledTime: scheduled,
                    chaperoneName: widget.connection.waliDetails?.name ?? 'Father',
                    waliEmail: _waliEmailController.text.trim(),
                  );
                  if (!context.mounted) return;
                  showRoadmapResultSnackBar(context, res);
                  if (res.success) {
                    setState(() => _activeStepIndex = 2);
                  }
                },
                icon: const Icon(Icons.calendar_month_rounded, color: AppColors.primaryBurgundy, size: 18),
                label: const Text(
                  'Pick Custom Date & Time',
                  style: TextStyle(color: AppColors.primaryBurgundy, fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primaryBurgundy),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(onPressed: () => setState(() => _activeStepIndex = 0), child: const Text('← Step 1')),
              TextButton(onPressed: () => setState(() => _activeStepIndex = 2), child: const Text('Step 3: Guide →')),
            ],
          ),
        ],
      ),
    );
  }

  // Step 3: Azura Family Meeting Guide
  Widget _buildStep3MeetingGuide() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1E6EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.primaryBurgundy, size: 20),
              const SizedBox(width: 8),
              Text(
                '3. Azura Family Meeting Guide',
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Azura helps you structure the conversation with grace and mutual adab. Azura never decides for you.',
            style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.mutedText),
          ),
          const SizedBox(height: 14),
          _buildGuideItem('Opening with Bismillah & Warm Duas', 'Begin with cordial greetings, reciprocal warm du\'as for both families, and establishing ease.'),
          _buildGuideItem('Parents Expressing Family Values', 'Allow parents to share what traditions and Islamic principles define their households.'),
          _buildGuideItem('Discussion on Timeline & Mahr', 'Discuss broad timelines for Nikah and wedding logistics in a constructive, unpressured manner.'),
          _buildGuideItem('Next Steps & Istikhara Window', 'Conclude with a respectful agreed timeline for both sides to make Istikhara and consult with family.'),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(onPressed: () => setState(() => _activeStepIndex = 1), child: const Text('← Step 2')),
              TextButton(onPressed: () => setState(() => _activeStepIndex = 3), child: const Text('Step 4: Video →')),
            ],
          ),
        ],
      ),
    );
  }

  // Step 4: In-App Group Video
  Widget _buildStep4GroupVideo(BarakahRoomMeeting? meeting) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1E6EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '4. In-App Group Video (Barakah Room)',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.darkText),
          ),
          const SizedBox(height: 6),
          Text(
            'Group video call with your Wali present as chaperone. Leaving does not end the room for others.',
            style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.mutedText),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF0F3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF5D3DE)),
            ),
            child: Column(
              children: [
                const Icon(Icons.videocam_rounded, color: AppColors.primaryBurgundy, size: 40),
                const SizedBox(height: 10),
                Text(
                  'Barakah Room Chaperoned Call',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primaryBurgundy),
                ),
                const SizedBox(height: 4),
                Text(
                  'Private video room. Only the two of you and the verified Wali can join.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () async {
                    final joinData = await widget.controller.getBarakahRoomJoinToken(
                      widget.connection.connectionId,
                      widget.connection.barakahMeeting?.meetingId,
                    );
                    if (!context.mounted) return;
                    if (joinData == null) {
                      showRoadmapResultSnackBar(
                        context,
                        const RoadmapActionResult(
                          success: false,
                          message: 'Please schedule a Barakah Room meeting in Step 2 first.',
                        ),
                      );
                      return;
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VideoCallPage(
                          item: ConversationItem(
                            id: widget.connection.connectionId,
                            partnerUserId: widget.connection.partnerId,
                            name: '${widget.connection.partnerName} & Wali',
                            avatarUrl: widget.connection.partnerPhoto,
                            lastMessage: 'Barakah Room',
                            time: 'Now',
                            isOnline: true,
                          ),
                          isIncoming: true,
                          isBarakahRoom: true,
                          incomingChannelName: joinData['channelName'],
                          incomingToken: joinData['token'],
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.video_call_rounded, color: Colors.white),
                  label: const Text('Enter Barakah Room Video', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBurgundy,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(onPressed: () => setState(() => _activeStepIndex = 2), child: const Text('← Step 3')),
              TextButton(onPressed: () => setState(() => _activeStepIndex = 4), child: const Text('Step 5: Checklist →')),
            ],
          ),
        ],
      ),
    );
  }

  // Step 5: Next-Step Checklist
  Widget _buildStep5FamilyChecklist() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1E6EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '5. Family Next-Step Checklist',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.darkText),
          ),
          const SizedBox(height: 6),
          Text(
            'Post-meeting reflections to ensure everyone is on the same page with mutual respect and transparency.',
            style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.mutedText),
          ),
          const SizedBox(height: 14),
          _buildChecklistItem('Family debrief conducted privately with Wali'),
          _buildChecklistItem('Both parties agree to perform Salatul-Istikhara'),
          _buildChecklistItem('Preliminary consensus on wedding timeline'),
          _buildChecklistItem('Agreed follow-up communication method with families'),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(onPressed: () => setState(() => _activeStepIndex = 3), child: const Text('← Step 4')),
              TextButton(
                onPressed: () async {
                  final result = await widget.controller.advanceStage(
                    widget.connection.connectionId,
                    RoadmapStage.moveTowardNikah,
                  );
                  if (!context.mounted) return;
                  showRoadmapResultSnackBar(context, result);
                  if (result.success && result.advancedToNextStage) {
                    widget.onContinue();
                  }
                },
                child: const Text('Proceed to Stage 7 →', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBurgundy)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  String _formatMeetingTime(DateTime t) {
    final local = t.toLocal();
    final h = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final m = local.minute.toString().padLeft(2, '0');
    final ampm = local.hour >= 12 ? 'PM' : 'AM';
    return '${_weekdays[local.weekday - 1]}, ${local.day} ${_months[local.month - 1]}, $h:$m $ampm';
  }

  /// Upcoming Friday at 8:00 PM (next week's if this Friday's slot has passed).
  DateTime _nextFridayEvening() {
    final now = DateTime.now();
    var d = DateTime(now.year, now.month, now.day, 20);
    while (d.weekday != DateTime.friday || !d.isAfter(now)) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  Widget _buildGuideItem(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.fiber_manual_record_rounded, size: 10, color: AppColors.primaryBurgundy),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkText)),
                Text(desc, style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          const Icon(Icons.check_box_outlined, color: Color(0xFF10B981), size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.darkText))),
        ],
      ),
    );
  }
}
