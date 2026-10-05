import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../controller/profile_setup_controller.dart';

class LookingForPage extends StatefulWidget {
  const LookingForPage({super.key});

  @override
  State<LookingForPage> createState() => _LookingForPageState();
}

class _LookingForPageState extends State<LookingForPage> {
  final _controller = ProfileSetupController();

  final List<String> _timelineOptions = const [
    'ASAP (1 - 3 Months)',
    'Within 6 Months',
    'Within 1 Year',
    '1 - 2 Years',
    'Flexible when right person is found',
  ];

  final List<String> _relocationOptions = const [
    'Yes, willing to relocate anywhere',
    'Open to discussion / Region dependent',
    'Prefer staying in my current city',
    'Looking for spouse to relocate to me',
  ];

  final List<String> _waliOptions = const [
    'Involved from Day 1 (Recommended)',
    'Involved after mutual match & initial chat',
    'Involved before first in-person meeting',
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
          'Looking For',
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
                    // Section 1: Marriage Timeline
                    _buildSectionHeader('Marriage Timeline', 'How soon are you planning to get married (Nikah)?'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _timelineOptions.map((opt) {
                        final isSel = _controller.marriageTimeline == opt;
                        return ChoiceChip(
                          label: Text(opt),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) setState(() => _controller.marriageTimeline = opt);
                          },
                          selectedColor: const Color(0xFF8C1436),
                          labelStyle: TextStyle(
                            color: isSel ? Colors.white : const Color(0xFF330410),
                            fontWeight: isSel ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 13,
                          ),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSel ? const Color(0xFF8C1436) : const Color(0xFFF1E4E8),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Section 2: Preferred Age Range
                    _buildSectionHeader(
                      'Preferred Age Range',
                      '${_controller.ageRangePreference.start.round()} - ${_controller.ageRangePreference.end.round()} years old',
                    ),
                    RangeSlider(
                      values: _controller.ageRangePreference,
                      min: 18,
                      max: 60,
                      divisions: 42,
                      activeColor: AppColors.rosePink,
                      inactiveColor: const Color(0xFFFDE8EF),
                      labels: RangeLabels(
                        '${_controller.ageRangePreference.start.round()}',
                        '${_controller.ageRangePreference.end.round()}',
                      ),
                      onChanged: (values) {
                        setState(() => _controller.ageRangePreference = values);
                      },
                    ),
                    const SizedBox(height: 20),

                    // Section 3: Relocation
                    _buildSectionHeader('Relocation Willingness', 'Moving city/country after marriage'),
                    const SizedBox(height: 10),
                    Column(
                      children: _relocationOptions.map((opt) {
                        final isSel = _controller.relocationWillingness == opt;
                        return _buildSelectableTile(
                          title: opt,
                          icon: Icons.flight_takeoff_rounded,
                          isSelected: isSel,
                          onTap: () => setState(() => _controller.relocationWillingness = opt),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Section 4: Wali Involvement
                    _buildSectionHeader('Wali / Guardian Involvement', 'When should guardians be informed?'),
                    const SizedBox(height: 10),
                    Column(
                      children: _waliOptions.map((opt) {
                        final isSel = _controller.waliInvolvement == opt;
                        return _buildSelectableTile(
                          title: opt,
                          icon: Icons.shield_rounded,
                          isSelected: isSel,
                          onTap: () => setState(() => _controller.waliInvolvement = opt),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),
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
                  _controller.completeLookingFor();
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            color: const Color(0xFF0F172A),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: GoogleFonts.inter(
            color: AppColors.mutedText,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildSelectableTile({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFDE8EF) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.rosePink : const Color(0xFFF1E4E8),
              width: isSelected ? 1.6 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.rosePink : AppColors.mutedText,
                size: 20,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF4C081B) : const Color(0xFF0F172A),
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded, color: AppColors.rosePink, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
