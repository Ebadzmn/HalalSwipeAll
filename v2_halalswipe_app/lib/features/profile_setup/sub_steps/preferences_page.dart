import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';
import '../controller/profile_setup_controller.dart';

class PreferencesPage extends StatefulWidget {
  const PreferencesPage({super.key});

  @override
  State<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends State<PreferencesPage> {
  final _controller = ProfileSetupController();

  RangeValues _ageRange = const RangeValues(22, 32);
  double _distanceMiles = 50;

  String _selectedLookingFor = 'Marriage';
  final List<String> _lookingForOptions = [
    'Marriage',
    'Open to Getting to Know',
    'Revert Partner',
    'Other',
  ];

  String _smokingPreference = 'Non-smoker';
  final List<String> _smokingOptions = [
    'Non-smoker',
    'Occasional',
    'Any',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF7F7), // Soft warm cream blush
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // 1. Step Header
              Center(
                child: Text(
                  '6. PREFERENCES',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF887D82),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 2. Monogram Logo
              Center(
                child: Image.asset(
                  'assets/logocolor.png',
                  width: 44,
                  height: 44,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/logononcolor.png',
                    width: 44,
                    height: 44,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 3. Headline & Subtitle
              Center(
                child: Text(
                  'Your Preferences',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 29,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF5E0B25),
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  'Help us find the right people for you.',
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF887D82),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // 4. Age Range Slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Age Range',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2C141C),
                    ),
                  ),
                  Text(
                    '${_ageRange.start.round()} - ${_ageRange.end.round()}',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2C141C),
                    ),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFF6E0D2A),
                  inactiveTrackColor: const Color(0xFFFDE4EC),
                  thumbColor: const Color(0xFF6E0D2A),
                  overlayColor: const Color(0xFF6E0D2A).withValues(alpha: 0.15),
                  trackHeight: 3.5,
                  rangeThumbShape: const RoundRangeSliderThumbShape(
                    enabledThumbRadius: 8.5,
                    elevation: 2,
                  ),
                ),
                child: RangeSlider(
                  values: _ageRange,
                  min: 18,
                  max: 60,
                  onChanged: (values) {
                    setState(() {
                      _ageRange = values;
                    });
                  },
                ),
              ),
              const SizedBox(height: 18),

              // 5. Location Distance Slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Location',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2C141C),
                    ),
                  ),
                  Text(
                    'Within ${_distanceMiles.round()} miles',
                    style: GoogleFonts.inter(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF5A484E),
                    ),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFF6E0D2A),
                  inactiveTrackColor: const Color(0xFFFDE4EC),
                  thumbColor: const Color(0xFF6E0D2A),
                  overlayColor: const Color(0xFF6E0D2A).withValues(alpha: 0.15),
                  trackHeight: 3.5,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 8.5,
                    elevation: 2,
                  ),
                ),
                child: Slider(
                  value: _distanceMiles,
                  min: 5,
                  max: 200,
                  onChanged: (value) {
                    setState(() {
                      _distanceMiles = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),

              // 6. Looking For Header & Options
              Text(
                'Looking For',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2C141C),
                ),
              ),
              const SizedBox(height: 12),

              Column(
                children: _lookingForOptions.map((opt) {
                  final isSelected = _selectedLookingFor == opt;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedLookingFor = opt;
                          });
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 58,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFFDF0F3) : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected ? const Color(0xFFE27C99) : const Color(0xFFF0E5E8),
                              width: isSelected ? 1.5 : 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Left Icon / Radio
                              if (opt == 'Marriage')
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF6E0D2A),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.favorite_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                )
                              else
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF6E0D2A)
                                          : const Color(0xFFD4C2C7),
                                      width: 2.0,
                                    ),
                                  ),
                                  child: isSelected
                                      ? Center(
                                          child: Container(
                                            width: 10,
                                            height: 10,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF6E0D2A),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                              const SizedBox(width: 14),

                              // Text Title
                              Expanded(
                                child: Text(
                                  opt,
                                  style: GoogleFonts.inter(
                                    fontSize: 14.5,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    color: isSelected
                                        ? const Color(0xFF5E0B25)
                                        : const Color(0xFF33161E),
                                  ),
                                ),
                              ),

                              // Right Indicator dot for Marriage
                              if (isSelected && opt == 'Marriage')
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF6E0D2A),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 18),
              const Divider(color: Color(0xFFF1E4E8), thickness: 1),
              const SizedBox(height: 14),

              // 7. Hard Dealbreakers Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.shield_rounded,
                        color: Color(0xFF6E0D2A),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'HARD DEALBREAKERS',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF6E0D2A),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Enforced strictly',
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF887D82),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Smoking Habit',
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2C141C),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.lock_rounded,
                        color: Color(0xFF6E0D2A),
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Dealbreaker',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF6E0D2A),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Segmented Buttons: Non-smoker | Occasional | Any
              Row(
                children: _smokingOptions.map((opt) {
                  final isSel = _smokingPreference == opt;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _smokingPreference = opt;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 38,
                          decoration: BoxDecoration(
                            color: isSel ? const Color(0xFF5E0B24) : const Color(0xFFFCF7F7),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSel ? const Color(0xFF5E0B24) : const Color(0xFFEADBDF),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              opt,
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                color: isSel ? Colors.white : const Color(0xFF5A484E),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 28),

              // 8. Bottom Save & Continue Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    _controller.completeVerification();
                    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6E0D2A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Save & Continue',
                        style: GoogleFonts.inter(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
