import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../controller/profile_setup_controller.dart';

class DealbreakersPage extends StatefulWidget {
  const DealbreakersPage({super.key});

  @override
  State<DealbreakersPage> createState() => _DealbreakersPageState();
}

class _DealbreakersPageState extends State<DealbreakersPage> {
  final _controller = ProfileSetupController();

  final List<_DealbreakerItem> _availableDealbreakers = const [
    _DealbreakerItem(
      id: 'Smoking / Vaping',
      title: 'Smoking / Vaping / Shisha',
      subtitle: 'Filter out smokers or occasional vapers',
      icon: Icons.smoke_free_rounded,
    ),
    _DealbreakerItem(
      id: 'Irregular Salah',
      title: 'Irregular Salah / Prayers',
      subtitle: 'Only match with practicing Muslims who pray',
      icon: Icons.access_time_rounded,
    ),
    _DealbreakerItem(
      id: 'Non-Halal Diet',
      title: 'Non-Halal Dietary Choices',
      subtitle: 'Must strictly adhere to halal foods',
      icon: Icons.restaurant_rounded,
    ),
    _DealbreakerItem(
      id: 'No Relocation',
      title: 'Unwillingness to Relocate',
      subtitle: 'Filter out candidates who cannot move',
      icon: Icons.location_off_rounded,
    ),
    _DealbreakerItem(
      id: 'In-Laws Disagreement',
      title: 'Living with In-Laws Issue',
      subtitle: 'Mismatch on future living preferences',
      icon: Icons.family_restroom_rounded,
    ),
    _DealbreakerItem(
      id: 'Marital Status Difference',
      title: 'Prior Marriage Disagreement',
      subtitle: 'Match only with specific marital histories',
      icon: Icons.favorite_border_rounded,
    ),
    _DealbreakerItem(
      id: 'Unclear Marriage Intention',
      title: 'Unclear Marriage Intention',
      subtitle: 'Only match with people ready to marry within about a year',
      icon: Icons.diamond_outlined,
    ),
    _DealbreakerItem(
      id: 'Has Children',
      title: 'Has Children',
      subtitle: 'Hide profiles that already have children',
      icon: Icons.child_care_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF0F172A), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Dealbreakers',
          style: GoogleFonts.inter(
            color: const Color(0xFF0F172A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner Notice
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDE8EF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.rosePink.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline_rounded, color: AppColors.rosePink, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Dealbreakers are your absolute non-negotiables. We will strictly exclude candidates who do not meet these criteria.',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF4C081B),
                                fontSize: 13,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      'Select Your Active Dealbreakers',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF0F172A),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Column(
                      children: _availableDealbreakers.map((item) {
                        final isActive = _controller.activeDealbreakers.contains(item.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isActive ? AppColors.rosePink : const Color(0xFFF1E4E8),
                                width: isActive ? 1.5 : 1.0,
                              ),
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
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? const Color(0xFF8C1436)
                                        : const Color(0xFFFDE8EF),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    color: isActive ? Colors.white : AppColors.rosePink,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: GoogleFonts.inter(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF0F172A),
                                        ),
                                      ),
                                      Text(
                                        item.subtitle,
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: AppColors.mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: isActive,
                                  activeColor: AppColors.rosePink,
                                  onChanged: (val) {
                                    setState(() {
                                      if (val) {
                                        _controller.activeDealbreakers.add(item.id);
                                      } else {
                                        _controller.activeDealbreakers.remove(item.id);
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom Save & Continue
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: CustomButton(
                text: 'Save & Continue',
                onPressed: () {
                  _controller.completeDealbreakers();
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DealbreakerItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;

  const _DealbreakerItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}
