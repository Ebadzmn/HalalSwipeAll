import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../controller/profile_setup_controller.dart';

class LifestyleValuesPage extends StatefulWidget {
  const LifestyleValuesPage({super.key});

  @override
  State<LifestyleValuesPage> createState() => _LifestyleValuesPageState();
}

class _LifestyleValuesPageState extends State<LifestyleValuesPage> {
  final _controller = ProfileSetupController();

  final List<String> _livingOptions = const [
    'With Family',
    'Independent / Own Home',
    'Shared / Roommates',
    'Flexible after marriage',
  ];

  final List<String> _dietOptions = const [
    'Strictly Halal Always',
    'Halal at Home',
    'Halal Meat & Seafood Only',
    'Vegetarian / Vegan',
  ];

  final List<String> _smokeOptions = const [
    'Never',
    'Occasionally / Shisha',
    'Planning to Quit',
  ];

  final List<String> _allLanguages = const [
    'Bengali',
    'English',
    'Arabic',
    'Urdu',
    'Hindi',
    'French',
    'German',
  ];

  final List<String> _allInterests = const [
    '🕌 Islamic Lectures',
    '📖 Quran Study',
    '📚 Reading Books',
    '✈️ Travel & Exploring',
    '🤝 Charity & Volunteering',
    '🍳 Cooking & Halal Foodie',
    '🏋️ Fitness & Gym',
    '💻 Tech & Coding',
    '☕ Coffee & Deep Chats',
    '🌿 Nature & Hiking',
    '👨‍👩‍👧‍👦 Family Time',
    '🎨 Art & Calligraphy',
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
          'Lifestyle & Values',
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
                    // Section 1: Living Arrangement
                    _buildSectionHeader('Living Arrangement', 'Current and future family plan'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _livingOptions.map((opt) {
                        final isSel = _controller.livingArrangement == opt;
                        return ChoiceChip(
                          label: Text(opt),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) setState(() => _controller.livingArrangement = opt);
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

                    // Section 2: Dietary Habits
                    _buildSectionHeader('Diet & Halal Food', 'Your daily halal food habits'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _dietOptions.map((opt) {
                        final isSel = _controller.dietPreference == opt;
                        return ChoiceChip(
                          label: Text(opt),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) setState(() => _controller.dietPreference = opt);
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

                    // Section 3: Smoking
                    _buildSectionHeader('Smoking / Vaping', 'Honest lifestyle transparency'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _smokeOptions.map((opt) {
                        final isSel = _controller.smokePreference == opt;
                        return ChoiceChip(
                          label: Text(opt),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) setState(() => _controller.smokePreference = opt);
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

                    // Section 4: Languages Spoken
                    _buildSectionHeader('Languages Spoken', 'Select all languages you speak'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _allLanguages.map((lang) {
                        final isSel = _controller.languages.contains(lang);
                        return FilterChip(
                          label: Text(lang),
                          selected: isSel,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _controller.languages.add(lang);
                              } else {
                                _controller.languages.remove(lang);
                              }
                            });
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

                    // Section 5: Interests & Hobbies
                    _buildSectionHeader('Interests & Passions', 'Select at least 3 passions'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _allInterests.map((interest) {
                        final isSel = _controller.interests.contains(interest);
                        return FilterChip(
                          label: Text(interest),
                          selected: isSel,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _controller.interests.add(interest);
                              } else {
                                _controller.interests.remove(interest);
                              }
                            });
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
                  _controller.completeLifestyle();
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
}
