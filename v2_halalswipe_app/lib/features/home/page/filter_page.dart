import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/home_controller.dart';

class FilterPage extends StatefulWidget {
  final HomeController? controller;
  const FilterPage({super.key, this.controller});

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  late RangeValues _ageRange;
  late double _distanceMiles;
  late TextEditingController _cityController;
  late bool _includeRelocation;

  late String _selectedEducation;
  final List<String> _educationOptions = [
    'Any',
    'High School',
    "Bachelor's Degree",
    "Master's Degree",
    'Doctorate / PhD',
    'Medical / Healthcare',
  ];

  late String _selectedProfession;
  final List<String> _professionOptions = [
    'Any',
    'Software / Tech',
    'Doctor / Healthcare',
    'Business / Finance',
    'Engineer',
    'Educator / Teacher',
    'Legal / Law',
    'Entrepreneur',
  ];

  String _selectedLookingFor = 'Marriage';
  final List<String> _lookingForOptions = [
    'Marriage',
    'Open to Getting to Know',
    'Revert Partner',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _ageRange = widget.controller?.activeAgeRange ?? const RangeValues(18, 45);
    _distanceMiles = widget.controller?.activeDistanceMiles ?? 50;
    _selectedEducation = widget.controller?.activeEducation ?? 'Any';
    _selectedProfession = widget.controller?.activeProfession ?? 'Any';
    _includeRelocation = widget.controller?.activeIncludeRelocation ?? true;
    _cityController = TextEditingController(text: widget.controller?.activeCity ?? '');
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _ageRange = const RangeValues(18, 45);
      _distanceMiles = 50;
      _selectedEducation = 'Any';
      _selectedProfession = 'Any';
      _selectedLookingFor = 'Marriage';
      _includeRelocation = true;
      _cityController.clear();
    });

    widget.controller?.resetFeed();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filters have been reset to default.'),
        duration: Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF6E0D2A),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF7F7), // Soft warm blush canvas
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Header Bar: Back Arrow (<), "Filters", "Reset"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Arrow Button
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFF2C141C),
                        size: 20,
                      ),
                    ),
                  ),

                  // Title "Filters"
                  Text(
                    'Filters',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF5E0B25),
                      letterSpacing: -0.3,
                    ),
                  ),

                  // Reset Button
                  InkWell(
                    onTap: _resetFilters,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
                      child: Text(
                        'Reset',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6E5E64),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Scrollable Filters Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Age Range Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Age Range',
                          style: GoogleFonts.inter(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2C141C),
                          ),
                        ),
                        Text(
                          '${_ageRange.start.round()} - ${_ageRange.end.round()} yrs',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6E0D2A),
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

                    // Distance Radius Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Distance Radius',
                          style: GoogleFonts.inter(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2C141C),
                          ),
                        ),
                        Text(
                          'Within ${_distanceMiles.round()} miles',
                          style: GoogleFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6E0D2A),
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
                    const SizedBox(height: 18),

                    // City / Diaspora Search Field
                    Text(
                      'Specific City or Diaspora',
                      style: GoogleFonts.inter(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2C141C),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE8DCE0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_city_rounded, color: Color(0xFF6E0D2A), size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _cityController,
                              style: GoogleFonts.inter(fontSize: 14.5, color: const Color(0xFF2C141C)),
                              decoration: InputDecoration(
                                hintText: 'e.g. Dhaka, London, New York...',
                                hintStyle: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF9E8B92)),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          if (_cityController.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF7A6B71)),
                              onPressed: () {
                                setState(() {
                                  _cityController.clear();
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Relocation Willingness Toggle Card
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFF1E6EA)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFDE8EF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.flight_takeoff_rounded, color: Color(0xFF6E0D2A), size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Open to Relocate',
                                  style: GoogleFonts.inter(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF2C141C),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Include matches willing to relocate globally',
                                  style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF6E5E64)),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _includeRelocation,
                            activeColor: const Color(0xFF6E0D2A),
                            onChanged: (val) {
                              setState(() {
                                _includeRelocation = val;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Education Dropdown Card
                    _buildDropdownCard(
                      label: 'Education',
                      selectedValue: _selectedEducation,
                      onTap: () => _showSelectionSheet(
                        title: 'Select Education Level',
                        options: _educationOptions,
                        currentValue: _selectedEducation,
                        onSelect: (val) {
                          setState(() {
                            _selectedEducation = val;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Profession Dropdown Card
                    _buildDropdownCard(
                      label: 'Profession',
                      selectedValue: _selectedProfession,
                      onTap: () => _showSelectionSheet(
                        title: 'Select Profession / Field',
                        options: _professionOptions,
                        currentValue: _selectedProfession,
                        onSelect: (val) {
                          setState(() {
                            _selectedProfession = val;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Looking For Section
                    Text(
                      'Looking For',
                      style: GoogleFonts.inter(
                        fontSize: 15.5,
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
                              borderRadius: BorderRadius.circular(20),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                height: 56,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFFFDF0F3) : const Color(0xFFF6ECEF),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFF6E0D2A) : Colors.transparent,
                                    width: isSelected ? 1.4 : 0.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    if (opt == 'Marriage' && isSelected)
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
                                            width: 1.8,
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

                                    // Option Name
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
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // 3. Bottom Apply Filters Button
            Padding(
              padding: const EdgeInsets.only(left: 22.0, right: 22.0, bottom: 20.0, top: 8.0),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    widget.controller?.applyFilters(
                      ageRange: _ageRange,
                      distanceMiles: _distanceMiles,
                      city: _cityController.text.trim(),
                      education: _selectedEducation,
                      profession: _selectedProfession,
                      includeRelocation: _includeRelocation,
                    );

                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Filters applied: Age ${_ageRange.start.round()}-${_ageRange.end.round()}, ${_cityController.text.isNotEmpty ? _cityController.text : "Within " + _distanceMiles.round().toString() + " miles"}',
                        ),
                        backgroundColor: const Color(0xFF6E0D2A),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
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
                    'Apply Filters',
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
    );
  }

  Widget _buildDropdownCard({
    required String label,
    required String selectedValue,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: const Color(0xFFF6ECEF),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2C141C),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedValue,
                    style: GoogleFonts.inter(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6E5E64),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF6E5E64),
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSelectionSheet({
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2C141C),
                  ),
                ),
                const SizedBox(height: 14),
                ...options.map((opt) {
                  final isSelected = opt == currentValue;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      opt,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? const Color(0xFF6E0D2A) : const Color(0xFF2C141C),
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded, color: Color(0xFF6E0D2A), size: 22)
                        : null,
                    onTap: () {
                      onSelect(opt);
                      Navigator.of(context).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
