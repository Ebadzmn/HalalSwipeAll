import 'package:flutter/material.dart';
import '../../readiness/page/readiness_page.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/safe_image.dart';
import '../../../routes/app_routes.dart';
import '../../profile_setup/controller/profile_setup_controller.dart';
import '../../profile_setup/page/profile_setup_page.dart';
import '../../profile_setup/sub_steps/basic_info_page.dart';
import '../../profile_setup/sub_steps/dealbreakers_page.dart';
import '../../profile_setup/sub_steps/deen_practice_page.dart';
import '../../profile_setup/sub_steps/intentions_page.dart';
import '../../profile_setup/sub_steps/lifestyle_values_page.dart';
import '../../profile_setup/sub_steps/verification_page.dart';

class MyProfilePage extends StatefulWidget {
  const MyProfilePage({super.key});

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  final ProfileSetupController _controller = ProfileSetupController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.fetchProfileData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        scrolledUnderElevation: 0,
        title: Text(
          'My Profile',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.darkText, size: 22),
            tooltip: 'Account Settings',
            onPressed: () => _showSettingsSheet(context),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final progress = _controller.progressPercentage;
          final percent = (progress * 100).toInt();

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Profile Hero Card
                _buildHeroCard(),

                const SizedBox(height: 18),

                // 2. Profile Completion Progress Card
                _buildProfileCompletionCard(percent),

                const SizedBox(height: 14),
                _buildSectionTile(
                  icon: Icons.verified_outlined,
                  title: 'Marriage Readiness & Intent Badge',
                  subtitle: 'Take the quiz and earn your Verified Intent badge',
                  isDone: false,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ReadinessPage()),
                  ),
                ),

                const SizedBox(height: 12),

                // 3. Quick Profile Management Sections
                Text(
                  'Profile Sections',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 12),

                _buildSectionTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Basic Info & Photos',
                  subtitle: '${_controller.profession} • ${_controller.education}',
                  isDone: _controller.isBasicInfoDone,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const BasicInfoPage()),
                    );
                    setState(() {});
                  },
                ),
                _buildSectionTile(
                  icon: Icons.mosque_outlined,
                  title: 'Deen & Practice',
                  subtitle: '${_controller.prayerFrequency} • ${_controller.religiousPracticeLevel}',
                  isDone: _controller.isDeenDone,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const DeenPracticePage()),
                    );
                    setState(() {});
                  },
                ),
                _buildSectionTile(
                  icon: Icons.spa_outlined,
                  title: 'Lifestyle & Values',
                  subtitle: '${_controller.livingArrangement} • ${_controller.dietPreference}',
                  isDone: _controller.isLifestyleDone,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const LifestyleValuesPage()),
                    );
                    setState(() {});
                  },
                ),
                _buildSectionTile(
                  icon: Icons.favorite_border_rounded,
                  title: 'Marriage Intentions',
                  subtitle: 'Timeline: ${_controller.marriageTimeline}',
                  isDone: _controller.isLookingForDone,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const IntentionsPage()),
                    );
                    setState(() {});
                  },
                ),
                _buildSectionTile(
                  icon: Icons.block_rounded,
                  title: 'Dealbreakers',
                  subtitle: '${_controller.activeDealbreakers.length} non-negotiables specified',
                  isDone: _controller.isDealbreakersDone,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const DealbreakersPage()),
                    );
                    setState(() {});
                  },
                ),
                _buildSectionTile(
                  icon: Icons.verified_user_outlined,
                  title: 'Amanah Verification & Wali',
                  subtitle: _controller.isSelfieVerified
                      ? 'Verified Muslim Identity • Wali Connected'
                      : 'Complete selfie and Wali connection',
                  isDone: _controller.isVerificationDone,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const VerificationPage()),
                    );
                    setState(() {});
                  },
                ),

                const SizedBox(height: 22),

                // 4. Halal Privacy & Safety Controls
                Text(
                  'Halal Privacy & Wali Settings',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 12),
                _buildPrivacySettingsCard(),

                const SizedBox(height: 24),

                // 5. Full Edit Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const ProfileSetupPage()),
                      );
                    },
                    icon: const Icon(Icons.edit_note_rounded, color: AppColors.primaryBurgundy, size: 20),
                    label: Text(
                      'Open Full Setup Wizard',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBurgundy,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryBurgundy, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  // 1. Hero Card
  Widget _buildHeroCard() {
    final isFemale = _controller.gender.toUpperCase() == 'SISTER' ||
        _controller.gender.toUpperCase() == 'FEMALE';
    final photoUrl = _controller.photos.isNotEmpty
        ? _controller.photos.first
        : (isFemale
            ? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500'
            : 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=500&auto=format&fit=crop&q=80');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1E6EA)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5E0B25).withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar with verification badge
              Stack(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFFDE8EF), width: 3),
                    ),
                    child: ClipOval(
                      child: SafeImage.networkOrFile(
                        photoUrl,
                        fit: BoxFit.cover,
                        fallbackWidget: Container(
                          color: const Color(0xFFFDE8EF),
                          child: const Icon(Icons.person_rounded, color: AppColors.primaryBurgundy, size: 40),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _controller.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDF0F3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_controller.age}',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryBurgundy,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_controller.profession} • ${_controller.location}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.mutedText),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.shield_rounded, color: Color(0xFF10B981), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          'Amanah Verified',
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('•', style: TextStyle(color: Colors.grey.shade400)),
                        const SizedBox(width: 8),
                        Text(
                          _controller.gender,
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFF1E6EA)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Intent', _controller.marriageTimeline),
              Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
              _buildStatItem('Salah', '5x Daily'),
              Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
              _buildStatItem('Wali', _controller.waliRelation),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 11, color: AppColors.mutedText, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkText),
        ),
      ],
    );
  }

  // 2. Profile Completion Progress
  Widget _buildProfileCompletionCard(int percent) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF52091F), Color(0xFF7A0F2B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF52091F).withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                'Profile Strength: $percent%',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  percent >= 80 ? 'High Barakah' : 'Needs Completion',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent / 100.0,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF9D1DC)),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Complete all sections to ensure compatible matches find your profile with maximum sincerity and clarity.',
            style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFFFDE8EF), height: 1.35),
          ),
        ],
      ),
    );
  }

  // 3. Section Tile
  Widget _buildSectionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDone,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1E6EA)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF0F3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.primaryBurgundy, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDone)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFECFDF5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded, color: Color(0xFF059669), size: 16),
                  )
                else
                  const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1), size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 4. Halal Privacy Controls
  Widget _buildPrivacySettingsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1E6EA)),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: AppColors.primaryBurgundy,
              title: Text(
                'Wali Active Supervision',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
              subtitle: Text(
                'Wali receives premarital notifications and chaperoned Barakah Room links.',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
              ),
              value: _controller.isWaliSupervisionActive,
              onChanged: (val) {
                _controller.updatePrivacySettings(isWaliActive: val);
              },
            ),
            const Divider(color: Color(0xFFF1E6EA)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: AppColors.primaryBurgundy,
              title: Text(
                'Blur Photo Until Mutual Match',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
              subtitle: Text(
                'Only unblurs photo after both profiles mutually like each other.',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
              ),
              value: _controller.isPhotoBlurred,
              onChanged: (val) {
                _controller.updatePrivacySettings(isBlurred: val);
              },
            ),
            const Divider(color: Color(0xFFF1E6EA)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: AppColors.primaryBurgundy,
              title: Text(
                'Show Profile in Discovery & Matches',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
              subtitle: Text(
                'When turned on, your profile is discoverable to compatible matches.',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
              ),
              value: _controller.showInDiscovery,
              onChanged: (val) {
                _controller.updatePrivacySettings(isDiscoveryVisible: val);
              },
            ),
            const Divider(color: Color(0xFFF1E6EA)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: AppColors.primaryBurgundy,
              title: Text(
                'Incognito Browsing Mode',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
              subtitle: Text(
                'Only visible to profiles that you personally like first.',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
              ),
              value: _controller.isIncognitoMode,
              onChanged: (val) {
                _controller.updatePrivacySettings(isIncognito: val);
              },
            ),
            const Divider(color: Color(0xFFF1E6EA)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: AppColors.primaryBurgundy,
              title: Text(
                'Show When I Was Last Active',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.darkText),
              ),
              subtitle: Text(
                'Others see only a rough label such as "Active this week", never an exact time.',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
              ),
              value: _controller.showLastActive,
              onChanged: (val) {
                _controller.updatePrivacySettings(isLastActiveVisible: val);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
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
                  leading: const Icon(Icons.help_outline_rounded, color: AppColors.primaryBurgundy),
                  title: const Text('Community Guidelines & Halal Standards'),
                  onTap: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('HalalSwipe adheres to Islamic premarital conduct standards.')),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded, color: AppColors.primaryBurgundy),
                  title: const Text('Privacy Policy & Data Security'),
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: Color(0xFFDC2626)),
                  title: const Text('Log Out', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await StorageService().clearSession();
                    ProfileSetupController().reset();
                    if (context.mounted) {
                      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
