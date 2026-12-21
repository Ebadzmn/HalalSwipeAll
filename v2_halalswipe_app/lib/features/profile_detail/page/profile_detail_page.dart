import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/safe_image.dart';
import '../../../routes/app_routes.dart';
import '../../home/controller/home_controller.dart';
import '../widgets/match_insights_section.dart';
import '../../readiness/widgets/intent_badge.dart';
import '../../home/widgets/its_a_match_dialog.dart';
import '../../messages/data/chat_repository.dart';
import '../../messages/data/matching_repository.dart';
import '../../messages/page/audio_call_page.dart';
import '../../messages/page/messages_page.dart';
import '../../profile_setup/controller/profile_setup_controller.dart';

class ProfileDetailPage extends StatefulWidget {
  final MatchProfile profile;
  final bool isMatched;
  final String? matchId;

  const ProfileDetailPage({
    super.key,
    required this.profile,
    this.isMatched = false,
    this.matchId,
  });

  @override
  State<ProfileDetailPage> createState() => _ProfileDetailPageState();
}

class _ProfileDetailPageState extends State<ProfileDetailPage> {
  int _currentPhotoIndex = 0;
  // Never trust the caller's isMatched flag: confirm with the backend, which
  // only lists real (mutual-like) matches.
  bool _isMatched = false;
  bool _matchChecked = false;
  String? _verifiedMatchId;

  String get _partnerId =>
      widget.profile.userId.isNotEmpty ? widget.profile.userId : widget.profile.id;

  @override
  void initState() {
    super.initState();
    _verifyMatch();
  }

  Future<void> _verifyMatch() async {
    String? matchId;
    try {
      final res = await _matchingRepo.getMatchesAndConversations();
      if (res.isSuccess && res.data != null) {
        final data = res.data!['data'] ?? res.data!;
        final all = [
          ...((data['conversations'] as List?) ?? const []),
          ...((data['newMatches'] as List?) ?? const []),
        ];
        for (final c in all) {
          if (c is! Map) continue;
          final partner = c['partner'];
          final pid = partner is Map ? partner['id']?.toString() : null;
          if (pid != null && pid == _partnerId) {
            matchId = c['matchId']?.toString();
            break;
          }
        }
      }
    } catch (_) {
      // Network error: stay locked (fail closed).
    }
    if (!mounted) return;
    setState(() {
      _isMatched = matchId != null && matchId.isNotEmpty;
      _verifiedMatchId = matchId;
      _matchChecked = true;
    });
  }
  bool _isActionLoading = false;
  final MatchingRepository _matchingRepo = MatchingRepository(ServiceLocator.networkCaller);

  ConversationItem _getConversationItem() {
    final partnerId = _partnerId;
    final fallbackMatchId = _verifiedMatchId ?? '';

    return ConversationItem(
      id: fallbackMatchId,
      partnerUserId: partnerId,
      name: widget.profile.name,
      avatarUrl: widget.profile.imageUrl.isNotEmpty
          ? widget.profile.imageUrl
          : 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500',
      lastMessage: 'Tap to chat with ${widget.profile.name}',
      time: 'Just now',
      isOnline: true,
      stageTag: 'Nikah Roadmap',
    );
  }

  bool _isSameGenderTarget() {
    final targetGender = widget.profile.gender.toUpperCase();
    if (targetGender.isEmpty) return false;
    final setupGender = ProfileSetupController().gender.toUpperCase();
    final myGender = (setupGender == 'BROTHER' || setupGender == 'MALE') ? 'MALE' : 'FEMALE';
    return targetGender == myGender;
  }

  void _openChatWithProfile() {
    if (!_isMatched || _isSameGenderTarget()) return;
    final item = _getConversationItem();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatDetailPage(item: item),
      ),
    );
  }

  void _startAudioCallWithProfile() {
    if (!_isMatched || _isSameGenderTarget()) return;
    final item = _getConversationItem();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AudioCallPage(item: item),
      ),
    );
  }

  Future<void> _handleSwipeAction(String action) async {
    if (_isActionLoading) return;
    if (action == 'LIKE' && _isSameGenderTarget()) return;
    setState(() => _isActionLoading = true);

    try {
      final targetId = widget.profile.userId.isNotEmpty
          ? widget.profile.userId
          : widget.profile.id;

      final res = await _matchingRepo.swipe(
        targetUserId: targetId,
        action: action,
      );

      if (!mounted) return;

      if (action == 'PASS') {
        Navigator.of(context).pop();
        return;
      }

      if (action == 'LIKE' && res.isSuccess && res.data != null) {
        final data = res.data!['data'] ?? res.data!;
        final bool isMatch = data['isMatch'] == true;
        if (isMatch) await _verifyMatch();

        if (isMatch) {
          ItsAMatchDialog.show(
            context,
            profile: widget.profile,
            onKeepSwiping: () {
              if (mounted) {
                Navigator.of(context).pop();
              }
            },
            onSendMessage: () {
              if (mounted) {
                Navigator.of(context).pop();
                _openChatWithProfile();
              }
            },
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.favorite_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Liked ${widget.profile.name}\'s profile!',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF8C1436),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              duration: const Duration(milliseconds: 1500),
            ),
          );
          Navigator.of(context).pop();
        }
      } else {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isActionLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 14.0),
          child: Center(
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                ),
                child: const Icon(
                  Icons.chevron_left_rounded,
                  color: Color(0xFF0F172A),
                  size: 24,
                ),
              ),
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          'Profile',
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        actions: [
          // Share Button
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Sharing ${profile.name}\'s profile...'),
                  duration: const Duration(milliseconds: 800),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
              ),
              child: const Icon(
                Icons.ios_share_rounded,
                color: Color(0xFF0F172A),
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // More Options Button
          Padding(
            padding: const EdgeInsets.only(right: 14.0),
            child: InkWell(
              onTap: () => _showMoreOptions(context),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                ),
                child: const Icon(
                  Icons.more_vert_rounded,
                  color: Color(0xFF0F172A),
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. Scrollable Profile Details Content
          SingleChildScrollView(
            padding: const EdgeInsets.only(
              left: 18.0,
              right: 18.0,
              top: 12.0,
              bottom: 120.0, // Space so all content scrolls cleanly above the floating overlay
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Main Photo Showcase Card
                _buildPhotoShowcaseCard(profile),
                const SizedBox(height: 16),

                // 2. Activity label (real, from backend) + Verified Intent badge
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (profile.activityLabel != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFA7F3D0), width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              profile.activityLabel!,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF059669),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (profile.verifiedIntent) const IntentBadge(),
                  ],
                ),
                const SizedBox(height: 10),

                // 3. Name, Age & Verified Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      profile.name,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${profile.age}',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF8C1436).withValues(alpha: 0.8),
                      ),
                    ),
                    if (profile.isVerified) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Color(0xFF8C1436),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 13,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),

                // 4. Profession & Location with Icons
                Row(
                  children: [
                    const Icon(
                      Icons.business_center_outlined,
                      color: Color(0xFF8C1436),
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${profile.profession} • ${profile.city}, ${profile.state}',
                        style: GoogleFonts.inter(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF8C1436),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Quick Attribute Pills (Height, Ethnicity, Deen)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildPill(icon: Icons.height_rounded, label: profile.height),
                    _buildPill(icon: Icons.public_rounded, label: profile.ethnicity),
                    _buildPill(icon: Icons.mosque_outlined, label: profile.prayerHabit.split('(').first.trim()),
                  ],
                ),
                const SizedBox(height: 16),

                // 5. Bio Quote Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE8EF).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFF1E6EA), width: 1.1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.format_quote_rounded,
                        color: Color(0xFF8C1436),
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '“${profile.bio}”',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                            color: const Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 6. Action Buttons: [ Message ] & [ Audio Call ]
                if (_isMatched)
                Row(
                  children: [
                    // Message Button
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => _openMessageSheet(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8C1436),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                'Message',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Audio Call Button
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton(
                          onPressed: _startAudioCallWithProfile,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.phone_outlined, color: Color(0xFF475569), size: 18),
                              const SizedBox(width: 8),
                              Text(
                                'Audio Call',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF334155),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // 7. 🕌 Religious Practice & Deen Values
                MatchInsightsSection(profile: profile),
                const SizedBox(height: 28),

                _buildSectionTitle('Religious Values & Practice', Icons.mosque_rounded),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.access_time_rounded,
                        label: 'SALAH (PRAYER)',
                        value: profile.prayerHabit,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.menu_book_rounded,
                        label: 'QURAN HABIT',
                        value: profile.quranHabit,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'MODESTY / ATTIRE',
                        value: profile.modesty,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.restaurant_rounded,
                        label: 'HALAL DIET',
                        value: profile.diet,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // 8. 💍 Marriage Intentions & Family Vision
                _buildSectionTitle('Marriage Intentions & Family', Icons.favorite_border_rounded),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.calendar_today_rounded,
                        label: 'TIMELINE',
                        value: profile.marriageTimeline,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.shield_outlined,
                        label: 'WALI INVOLVEMENT',
                        value: 'Wali Involved 🛡️',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.flight_takeoff_rounded,
                        label: 'RELOCATION',
                        value: profile.relocation,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.home_work_outlined,
                        label: 'LIVING PREFERENCE',
                        value: profile.livingPreference,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // 9. ✨ Personal Prompts & Reflections
                _buildSectionTitle('Personal Reflections', Icons.auto_awesome_rounded),
                const SizedBox(height: 12),
                ...profile.icebreakers.map(
                  (promptMap) => Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: _buildPromptCard(
                      prompt: promptMap['prompt'] ?? '',
                      answer: promptMap['answer'] ?? '',
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 10. 🎓 Education, Career & Background
                _buildSectionTitle('Education & Background', Icons.school_outlined),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.school_outlined,
                        label: 'EDUCATION',
                        value: profile.education,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.translate_rounded,
                        label: 'LANGUAGES',
                        value: profile.speaks,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.flag_outlined,
                        label: 'ETHNICITY',
                        value: profile.ethnicity,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.height_rounded,
                        label: 'HEIGHT',
                        value: profile.height,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // 11. 🎨 Interests & Hobbies
                _buildSectionTitle('Interests & Passions', Icons.local_activity_outlined),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...profile.interests.map((interest) => _buildInterestChip(interest)),
                  ],
                ),
                const SizedBox(height: 28),

                // 12. ⛔ Dealbreakers & Non-Negotiables
                _buildSectionTitle('Dealbreakers & Boundaries', Icons.block_rounded),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFFFE4E6), width: 1.2),
                  ),
                  child: Column(
                    children: profile.dealbreakers.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.cancel_outlined,
                              color: Color(0xFFE11D48),
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item,
                                style: GoogleFonts.inter(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF9F1239),
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 28),

                // 13. 🛡️ Trust & Safety Badge Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: const Icon(
                          Icons.verified_user_rounded,
                          color: Color(0xFF10B981),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verified HalalSwipe Member',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Selfie Verified • Wali Contact On-File • Pure Intentions',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),

          // 2. Floating Bottom Overlay Action Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.0),
                    Colors.white.withValues(alpha: 0.88),
                    Colors.white,
                  ],
                  stops: const [0.0, 0.35, 1.0],
                ),
              ),
              child: SafeArea(
                top: false,
                child: !_matchChecked
                    ? const SizedBox(
                        height: 60,
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.2, color: Color(0xFF8C1436)),
                          ),
                        ),
                      )
                    : _isMatched
                    ? Row(
                        children: [
                          // 1. Back / Close Button
                          InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                color: Color(0xFF64748B),
                                size: 22,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // 2. Audio Call Button
                          InkWell(
                            onTap: _startAudioCallWithProfile,
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDE8EF),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFF7CAD7),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF8C1436).withValues(alpha: 0.15),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.call_rounded,
                                color: Color(0xFF8C1436),
                                size: 22,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // 3. Direct Message Button
                          Expanded(
                            child: InkWell(
                              onTap: _openChatWithProfile,
                              borderRadius: BorderRadius.circular(28),
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF8C1436), Color(0xFF5E0B25)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF8C1436).withValues(alpha: 0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.chat_bubble_rounded,
                                      color: Colors.white,
                                      size: 19,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Direct Message',
                                      style: GoogleFonts.inter(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // 1. Pass / Close Button
                          InkWell(
                            onTap: _isActionLoading ? null : () => _handleSwipeAction('PASS'),
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Color(0xFF7C8BA0),
                                size: 30,
                              ),
                            ),
                          ),

                          // 3. Like / Heart Button
                          InkWell(
                            onTap: _isActionLoading ? null : () => _handleSwipeAction('LIKE'),
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: const Color(0xFF8C1436),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF8C1436).withValues(alpha: 0.40),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: _isActionLoading
                                  ? const Center(
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.favorite_rounded,
                                      color: Colors.white,
                                      size: 30,
                                    ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoShowcaseCard(MatchProfile profile) {
    return Container(
      height: 380,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Photo Image (blurred until mutual match if user enabled Photo Blur)
            ImageFiltered(
              imageFilter: (profile.isPhotoBlurred && !widget.isMatched)
                  ? ImageFilter.blur(sigmaX: 18, sigmaY: 18)
                  : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
              child: SafeImage.networkOrFile(
                profile.imageUrl,
                fit: BoxFit.cover,
                fallbackWidget: Container(
                  color: const Color(0xFF8C1436),
                  child: const Center(
                    child: Icon(Icons.person_rounded, size: 80, color: Colors.white70),
                  ),
                ),
              ),
            ),

            // Top Gradient & Bottom Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.35, 0.65, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0.40),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.45),
                      Colors.black.withValues(alpha: 0.90),
                    ],
                  ),
                ),
              ),
            ),

            // Top Badges Row
            Positioned(
              top: 14,
              left: 14,
              right: 14,
              child: Row(
                children: [
                  // Match Score Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFF8C1436),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${profile.matchPercentage}% Match',
                          style: GoogleFonts.inter(
                            color: const Color(0xFF0F172A),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Distance Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '1.4 Km away',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Fullscreen Button
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.crop_free_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Name, Age, and Carousel Indicator inside Image
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Activity pill (only when the user shares it)
                  if (profile.activityLabel != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        profile.activityLabel!,
                        style: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  const SizedBox(height: 6),

                  // Large Title: Name-Age
                  Text(
                    '${profile.name}-${profile.age}',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // 1-line bio preview
                  Text(
                    profile.bio,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Carousel Indicator Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 22,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 4),
                      _buildDot(),
                      const SizedBox(width: 4),
                      _buildDot(),
                      const SizedBox(width: 4),
                      _buildDot(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot() {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF8C1436), size: 19),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0F172A),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildPill({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF8C1436), size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptCard({required String prompt, required String answer}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            prompt,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF8C1436),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            answer,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF334155),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFFDE8EF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF8C1436),
              size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF94A3B8),
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openMessageSheet(BuildContext context) {
    if (!_isMatched) return;
    final TextEditingController textController = TextEditingController(
      text: 'Assalamu Alaikum ${widget.profile.name}! I came across your profile and liked your values.',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Send Message to ${widget.profile.name}',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: TextField(
                  controller: textController,
                  maxLines: 3,
                  style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF0F172A)),
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.all(14),
                    border: InputBorder.none,
                    hintText: 'Type your message...',
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    final text = textController.text.trim();
                    if (text.isEmpty) return;

                    Navigator.of(sheetCtx).pop();

                    // Send message via ChatRepository and open chat
                    final item = _getConversationItem();
                    String resolvedMatchId = item.id;
                    try {
                      final chatRepo = ChatRepository(ServiceLocator.networkCaller);
                      final res = await chatRepo.sendMessage(
                        matchId: item.id,
                        content: text,
                      );
                      if (res.isSuccess && res.data != null) {
                        final data = res.data!['data'] ?? res.data!;
                        final mId = data['matchId']?.toString();
                        if (mId != null && mId.isNotEmpty) {
                          resolvedMatchId = mId;
                        }
                      }
                    } catch (_) {}

                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Message sent to ${widget.profile.name}!'),
                        backgroundColor: const Color(0xFF10B981),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    final updatedItem = ConversationItem(
                      id: resolvedMatchId,
                      partnerUserId: item.partnerUserId,
                      name: item.name,
                      avatarUrl: item.avatarUrl,
                      lastMessage: text,
                      time: 'Just now',
                      isOnline: true,
                      stageTag: item.stageTag,
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChatDetailPage(item: updatedItem),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8C1436),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Send Message',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.block_rounded, color: Color(0xFFEF4444)),
                title: Text('Block Profile', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFFEF4444))),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined, color: Color(0xFF64748B)),
                title: Text('Report Profile', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
