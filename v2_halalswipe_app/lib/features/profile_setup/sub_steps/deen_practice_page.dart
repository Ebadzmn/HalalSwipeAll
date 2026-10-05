import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../controller/profile_setup_controller.dart';

class DeenPracticePage extends StatefulWidget {
  const DeenPracticePage({super.key});

  @override
  State<DeenPracticePage> createState() => _DeenPracticePageState();
}

class _DeenPracticePageState extends State<DeenPracticePage> {
  final _controller = ProfileSetupController();

  final List<String> _prayerOptions = const [
    'Always (5 Times Daily)',
    'Usually / Most Prayers',
    'Sometimes / On Weekends',
    'Striving & Learning to Pray',
  ];

  final List<String> _fastingOptions = const [
    'Ramadan & Voluntary Sunnah (Mon/Thu)',
    'Ramadan Only',
    'Striving to complete Ramadan',
  ];

  final List<String> _modestyOptionsBrother = const [
    'Sunnah Beard & Modest Attire',
    'Trimmed Beard & Modest',
    'Clean Shaven & Modest',
  ];

  final List<String> _modestyOptionsSister = const [
    'Niqab & Abaya',
    'Hijab & Modest Clothes',
    'Modest Clothes (No Hijab currently)',
    'Planning to start Hijab',
  ];

  final List<String> _quranOptions = const [
    'Daily Quran Reader & Tadabbur',
    'Weekly / Surah Kahf regularly',
    'Occasionally',
    'Learning Arabic & Recitation',
  ];

  final List<String> _practiceLevelOptions = const [
    'Very Practicing',
    'Practicing & Learning',
    'Moderately Practicing',
    'Revert / Fresh to Deen',
  ];

  @override
  Widget build(BuildContext context) {
    final isBrother = _controller.gender == 'Brother';
    final modestyOptions = isBrother ? _modestyOptionsBrother : _modestyOptionsSister;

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
          'Deen & Practice',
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
                    // Section 1: Prayer / Salah
                    _buildSectionHeader('Salah / Daily Prayers', 'How often do you pray your 5 daily prayers?'),
                    const SizedBox(height: 10),
                    Column(
                      children: _prayerOptions.map((opt) {
                        final isSel = _controller.prayerFrequency == opt;
                        return _buildSelectableTile(
                          title: opt,
                          icon: Icons.access_time_filled_rounded,
                          isSelected: isSel,
                          onTap: () => setState(() => _controller.prayerFrequency = opt),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Section 2: Fasting
                    _buildSectionHeader('Fasting (Sawm)', 'Fasting habits throughout the year'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _fastingOptions.map((opt) {
                        final isSel = _controller.fastingPractice == opt;
                        return ChoiceChip(
                          label: Text(opt),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) setState(() => _controller.fastingPractice = opt);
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

                    // Section 3: Modesty / Dressing
                    _buildSectionHeader(
                      isBrother ? 'Sunnah & Modesty' : 'Hijab & Modesty',
                      isBrother ? 'Facial hair & modest dressing' : 'Hijab / Niqab practice',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: modestyOptions.map((opt) {
                        final isSel = _controller.modestyPractice == opt;
                        return ChoiceChip(
                          label: Text(opt),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) setState(() => _controller.modestyPractice = opt);
                          },
                          selectedColor: AppColors.rosePink,
                          labelStyle: TextStyle(
                            color: isSel ? Colors.white : const Color(0xFF330410),
                            fontWeight: isSel ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 13,
                          ),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSel ? AppColors.rosePink : const Color(0xFFF1E4E8),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Section 4: Quran Connection
                    _buildSectionHeader('Connection with the Quran', 'Recitation and reflection habit'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _quranOptions.map((opt) {
                        final isSel = _controller.quranHabit == opt;
                        return ChoiceChip(
                          label: Text(opt),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) setState(() => _controller.quranHabit = opt);
                          },
                          selectedColor: AppColors.rosePink,
                          labelStyle: TextStyle(
                            color: isSel ? Colors.white : const Color(0xFF330410),
                            fontWeight: isSel ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 13,
                          ),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSel ? AppColors.rosePink : const Color(0xFFF1E4E8),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Section 5: Religious Self-Description
                    _buildSectionHeader('Religious Practice Level', 'How would you describe your practice?'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _practiceLevelOptions.map((opt) {
                        final isSel = _controller.religiousPracticeLevel == opt;
                        return ChoiceChip(
                          label: Text(opt),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) setState(() => _controller.religiousPracticeLevel = opt);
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
                  _controller.completeDeen();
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
                    fontSize: 14.5,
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
