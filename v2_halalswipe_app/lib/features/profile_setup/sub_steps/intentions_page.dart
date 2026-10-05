import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';
import '../controller/profile_setup_controller.dart';
import 'preferences_page.dart';

class IntentionsPage extends StatefulWidget {
  const IntentionsPage({super.key});

  @override
  State<IntentionsPage> createState() => _IntentionsPageState();
}

class _IntentionsPageState extends State<IntentionsPage> {
  final _controller = ProfileSetupController();

  final Set<String> _selectedIntentions = {'Looking for Marriage'};

  final List<Map<String, dynamic>> _options = [
    {
      'title': 'Looking for Marriage',
      'icon': Icons.favorite_rounded,
    },
    {
      'title': 'Open to Getting to Know',
      'icon': Icons.favorite_border_rounded,
    },
    {
      'title': 'Muslim Revert Partner',
      'icon': Icons.person_rounded,
    },
    {
      'title': 'Friendship (Halal)',
      'icon': Icons.chat_bubble_rounded,
    },
  ];

  void _toggleOption(String title) {
    setState(() {
      if (_selectedIntentions.contains(title)) {
        if (_selectedIntentions.length > 1) {
          _selectedIntentions.remove(title);
        }
      } else {
        _selectedIntentions.add(title);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF7F7), // Soft warm cream blush
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // 1. Step Indicator Text
              Text(
                '4. YOUR INTENTIONS',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF887D82),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 18),

              // 2. Brand Monogram Emblem
              Image.asset(
                'assets/logocolor.png',
                width: 48,
                height: 48,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/logononcolor.png',
                  width: 48,
                  height: 48,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),

              // 3. Headline: "What Brings You Here?"
              Text(
                'What Brings You Here?',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 29,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF5E0B25),
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),

              // 4. Subtitle: "Select all that apply."
              Text(
                'Select all that apply.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF887D82),
                ),
              ),
              const SizedBox(height: 36),

              // 5. Intentions Selection Cards List
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _options.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final option = _options[index];
                    final title = option['title'] as String;
                    final icon = option['icon'] as IconData;
                    final isSelected = _selectedIntentions.contains(title);

                    return _buildOptionCard(
                      title: title,
                      icon: icon,
                      isSelected: isSelected,
                      onTap: () => _toggleOption(title),
                    );
                  },
                ),
              ),

              // 6. Bottom Continue Button
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      _controller.completeLookingFor();
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6E0D2A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(27),
                      ),
                    ),
                    child: Text(
                      'Save & Continue',
                      style: GoogleFonts.inter(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFDF0F3) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? const Color(0xFFE27C99) : const Color(0xFFF0E5E8),
              width: isSelected ? 1.6 : 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon on Left
              Icon(
                icon,
                color: const Color(0xFF6E0D2A),
                size: 22,
              ),
              const SizedBox(width: 16),

              // Title
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? const Color(0xFF5E0B25) : const Color(0xFF33161E),
                  ),
                ),
              ),

              // Circular Checkmark on Right when selected
              if (isSelected)
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Color(0xFF6E0D2A),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
