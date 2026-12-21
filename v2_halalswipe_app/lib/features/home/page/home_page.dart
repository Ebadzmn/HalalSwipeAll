import 'package:flutter/material.dart';
import '../widgets/daily_picks_section.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/socket_service.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/loader.dart';
import '../controller/home_controller.dart';
import '../widgets/home_bottom_nav_bar.dart';
import '../widgets/home_match_card.dart';
import '../widgets/its_a_match_dialog.dart';
import '../widgets/my_match_card_item.dart';
import '../../azura/page/azura_advisor_page.dart';
import '../../messages/page/messages_page.dart';
import '../../profile/page/my_profile_page.dart';
import '../../ummah/page/ummah_page.dart';
import 'filter_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeController _controller;
  String _selectedLocation = 'New York, NY';
  int _selectedFilterIndex = 0;

  final List<String> _quickFilters = const [
    '✨ All Matches',
    '🕌 5 Daily Prayers',
    '🎓 Higher Educated',
    '🛡️ Wali Connected',
    '💍 Marriage in 1 Yr',
    '📍 Within 25 Miles',
  ];

  @override
  void initState() {
    super.initState();
    SocketService().connect();
    _controller = HomeController();
    _controller.loadFeed();
    _controller.loadDaily();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF9),
      bottomNavigationBar: ListenableBuilder(
        listenable: _controller,
        builder: (context, child) {
          return HomeBottomNavBar(
            currentIndex: _controller.currentNavIndex,
            onTap: (index) {
              _controller.setNavIndex(index);
              if (index != 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Switched to ${['Matches', 'Messages', 'Azura AI', 'Profile', 'Ummah Community'][index]}'),
                    duration: const Duration(milliseconds: 700),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          );
        },
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, child) {
            if (_controller.currentNavIndex == 1) {
              return const MessagesPage(showAppBar: false);
            }
            if (_controller.currentNavIndex == 2) {
              return const AzuraAdvisorPage(showAppBar: false);
            }
            if (_controller.currentNavIndex == 3) {
              return const MyProfilePage();
            }
            if (_controller.currentNavIndex == 4) {
              return const UmmahPage(showAppBar: false);
            }

            return RefreshIndicator(
              color: const Color(0xFF6E0D2A),
              backgroundColor: Colors.white,
              onRefresh: () async {
                await _controller.loadFeed();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  const SizedBox(height: 8),

                  // 1. Top Bar: Location (Left) & Notification Bell (Right)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Location Selector (Icon + Column with 'Location' and 'City ▾')
                        InkWell(
                          onTap: () => _showLocationSelector(context),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFDE8EF),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFFF1E6EA), width: 1.1),
                                  ),
                                  child: const Icon(
                                    Icons.location_on_outlined,
                                    color: Color(0xFF8C1436),
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Location',
                                      style: GoogleFonts.inter(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF64748B),
                                        height: 1.1,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _selectedLocation,
                                          style: GoogleFonts.inter(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: Color(0xFF0F172A),
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Notification Bell Button
                        InkWell(
                          onTap: () => _showNotificationsSheet(context),
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFF1E6EA), width: 1.1),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF4C081B).withValues(alpha: 0.035),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.notifications_none_rounded,
                              color: Color(0xFF0F172A),
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2. Search Bar (1 Step Below)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF1E6EA), width: 1.1),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4C081B).withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 14),
                          const Icon(
                            Icons.search_rounded,
                            color: Color(0xFF94A3B8),
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              style: GoogleFonts.inter(
                                color: const Color(0xFF0F172A),
                                fontSize: 14,
                              ),
                              cursorColor: const Color(0xFF8C1436),
                              decoration: InputDecoration(
                                hintText: 'Search',
                                hintStyle: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFF94A3B8),
                                  fontWeight: FontWeight.w400,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          // Filter Icon Button
                          InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => FilterPage(controller: _controller),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFDE8EF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.tune_rounded,
                                  color: Color(0xFF8C1436),
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 3. Quick Filter Tags / Chips (Horizontal Scrollable)
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickFilters.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final isSelected = _selectedFilterIndex == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedFilterIndex = index;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF8C1436) : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isSelected ? const Color(0xFF8C1436) : const Color(0xFFE2E8F0),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isSelected
                                      ? const Color(0xFF8C1436).withValues(alpha: 0.22)
                                      : Colors.black.withValues(alpha: 0.02),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                _quickFilters[index],
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: isSelected ? Colors.white : const Color(0xFF475569),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 4. Tab Capsule Switcher: "For You" & "Nearby"
                  Center(
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9), // Soft Slate Pill
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildHeaderTab(
                            title: 'For You',
                            isSelected: _controller.selectedHeaderTab == 0,
                            onTap: () => _controller.setHeaderTab(0),
                          ),
                          _buildHeaderTab(
                            title: 'Nearby',
                            isSelected: _controller.selectedHeaderTab == 1,
                            onTap: () => _controller.setHeaderTab(1),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 5. Main Discovery Card
                  SizedBox(
                    height: 480,
                    child: _buildBody(),
                  ),

                  // 6. Pagination Dots below card
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _controller.profiles.isNotEmpty ? _controller.profiles.length : 3,
                        (index) {
                          final isCur = _controller.currentIndex == index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isCur ? 7 : 5,
                            height: isCur ? 7 : 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCur ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  if (_controller.dailyMatches.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    DailyPicksSection(matches: _controller.dailyMatches),
                  ],

                  if (_controller.curatedMatches.isNotEmpty) ...[
                    const SizedBox(height: 16),

                    // 7. "My Matches" Section Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFDE8EF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.favorite_rounded,
                                  color: Color(0xFF6E0D2A),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'My Matches',
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2C141C),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6E0D2A),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${_controller.curatedMatches.length}',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Viewing all compatible matches.'),
                                  duration: Duration(milliseconds: 700),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                              child: Text(
                                'See All',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF6E0D2A),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 4.0),
                      child: Text(
                        'Curated profiles matching your intentions & dealbreakers',
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          color: const Color(0xFF7A6B71),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 8. Staggered / Masonry 2-Column Offset Layout of My Matches Cards
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Column
                          Expanded(
                            child: Column(
                              children: List.generate(
                                (_controller.curatedMatches.length + 1) ~/ 2,
                                (colIndex) {
                                  final itemIndex = colIndex * 2;
                                  final match = _controller.curatedMatches[itemIndex];
                                  final cardHeight = (colIndex % 2 == 0) ? 245.0 : 265.0;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16.0),
                                    child: MyMatchCardItem(
                                      profile: match,
                                      height: cardHeight,
                                      isStarBadge: itemIndex % 2 == 1,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Right Column (with staggered top offset)
                          Expanded(
                            child: Column(
                              children: [
                                // Staggered top offset for beautiful masonry waterfall look
                                const SizedBox(height: 24),
                                ...List.generate(
                                  _controller.curatedMatches.length ~/ 2,
                                  (colIndex) {
                                    final itemIndex = (colIndex * 2) + 1;
                                    final match = _controller.curatedMatches[itemIndex];
                                    final cardHeight = (colIndex % 2 == 0) ? 260.0 : 240.0;
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 16.0),
                                      child: MyMatchCardItem(
                                        profile: match,
                                        height: cardHeight,
                                        isStarBadge: itemIndex % 2 == 1,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                ],
              ),
            ),
          );
        },
      ),
      ),
    );
  }

  Widget _buildHeaderTab({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_controller.isLoading) {
      return const Center(child: Loader());
    }

    final currentProfile = _controller.currentProfile;
    if (currentProfile == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: Color(0xFFFDE8EF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_outline_rounded,
                  size: 54,
                  color: Color(0xFF8C1436),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'No More Profiles Right Now!',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You have reviewed today\'s top matches. Check back soon for new compatible profiles.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Refresh Matches',
                width: 200,
                backgroundColor: const Color(0xFF8C1436),
                onPressed: _controller.resetFeed,
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: HomeMatchCard(
        key: ValueKey(currentProfile.id),
        profile: currentProfile,
        onLike: () async {
          final likedProfile = currentProfile;
          final isMatch = await _controller.swipeRight();
          if (isMatch && mounted) {
            ItsAMatchDialog.show(
              context,
              profile: likedProfile,
              onSendMessage: () {
                _controller.setNavIndex(1);
              },
            );
          }
        },
        onPass: () {
          _controller.swipeLeft();
        },
      ),
    );
  }

  void _showLocationSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Match Region',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 14),
              _buildLocationTile('New York, NY', _selectedLocation == 'New York, NY'),
              _buildLocationTile('Seattle, WA', _selectedLocation == 'Seattle, WA'),
              _buildLocationTile('Chicago, IL', _selectedLocation == 'Chicago, IL'),
              _buildLocationTile('Dallas, TX', _selectedLocation == 'Dallas, TX'),
              _buildLocationTile('Houston, TX', _selectedLocation == 'Houston, TX'),
              _buildLocationTile('London, UK', _selectedLocation == 'London, UK'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLocationTile(String title, bool isSelected) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.location_on_rounded, color: Color(0xFF8C1436), size: 22),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? const Color(0xFF8C1436) : const Color(0xFF0F172A),
        ),
      ),
      trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: Color(0xFF8C1436), size: 20) : null,
      onTap: () {
        setState(() {
          _selectedLocation = title;
        });
        Navigator.of(context).pop();
      },
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notifications',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    'Mark all read',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFE83D6D),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFDE8EF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.favorite_rounded, color: Color(0xFF8C1436), size: 20),
                ),
                title: Text(
                  'New Match Interest!',
                  style: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Someone compatible viewed your profile and liked your values.',
                  style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF64748B)),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Match Filters',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Age Preference (20 - 30)',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Text(
                'Religious Practice: Practicing / 5 Daily Prayers',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8C1436),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    'Apply Filters',
                    style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlaceholderTab({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFFFDE8EF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF6E0D2A), size: 38),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF2C141C),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF9E8B92),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
