import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/safe_image.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../controller/profile_setup_controller.dart';

class BasicInfoPage extends StatefulWidget {
  const BasicInfoPage({super.key});

  @override
  State<BasicInfoPage> createState() => _BasicInfoPageState();
}

class _BasicInfoPageState extends State<BasicInfoPage> {
  final _controller = ProfileSetupController();
  late final TextEditingController _professionCtrl;
  late final TextEditingController _locationCtrl;
  final Set<int> _uploadingSlots = {};
  bool _isSaving = false;

  final List<String> _maritalOptions = const [
    'Never Married',
    'Divorced',
    'Widowed',
    'Annulled',
  ];

  final List<String> _educationOptions = const [
    'High School',
    'Bachelor\'s Degree',
    'Master\'s Degree',
    'Doctorate / PhD',
    'Islamic Studies / Alim',
  ];

  @override
  void initState() {
    super.initState();
    _professionCtrl = TextEditingController(text: _controller.profession);
    _locationCtrl = TextEditingController(text: _controller.location);
  }

  @override
  void dispose() {
    _professionCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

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
          'Basic Information',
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
                    // Section 1: Photos & Privacy
                    _buildSectionHeader('Profile Photos', 'Add at least 2 clear, modest photos'),
                    const SizedBox(height: 12),
                    _buildPhotoGrid(),
                    const SizedBox(height: 16),
                    _buildBlurPrivacyToggle(),
                    const SizedBox(height: 24),

                    // Section 2: Gender
                    _buildSectionHeader('I am a', 'Select your identity'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSelectCard(
                            title: 'Brother',
                            subtitle: 'Groom profile',
                            icon: Icons.face_rounded,
                            isSelected: _controller.gender == 'Brother',
                            onTap: () => setState(() => _controller.gender = 'Brother'),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _buildSelectCard(
                            title: 'Sister',
                            subtitle: 'Bride profile',
                            icon: Icons.face_3_rounded,
                            isSelected: _controller.gender == 'Sister',
                            onTap: () => setState(() => _controller.gender = 'Sister'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Section 3: Height & Location
                    _buildSectionHeader('Height', '${_controller.heightCm} cm (${(_controller.heightCm / 30.48).toStringAsFixed(1)} ft)'),
                    Slider(
                      value: _controller.heightCm.toDouble(),
                      min: 140,
                      max: 210,
                      divisions: 70,
                      activeColor: AppColors.rosePink,
                      inactiveColor: const Color(0xFFFDE8EF),
                      onChanged: (val) {
                        setState(() => _controller.heightCm = val.round());
                      },
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _locationCtrl,
                      labelText: 'Current City / Location',
                      hintText: 'e.g. Dallas, TX, USA',
                      prefixIcon: const Icon(Icons.location_on_rounded, color: AppColors.rosePink, size: 20),
                    ),
                    const SizedBox(height: 18),

                    CustomTextField(
                      controller: _professionCtrl,
                      labelText: 'Profession / Job Title',
                      hintText: 'e.g. Software Engineer, Doctor, Teacher',
                      prefixIcon: const Icon(Icons.work_rounded, color: AppColors.rosePink, size: 20),
                    ),
                    const SizedBox(height: 24),

                    // Section 4: Education Dropdown / Chips
                    _buildSectionHeader('Education Level', 'Select highest degree achieved'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _educationOptions.map((edu) {
                        final isSel = _controller.education == edu;
                        return ChoiceChip(
                          label: Text(edu),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) setState(() => _controller.education = edu);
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

                    // Section 5: Marital Status
                    _buildSectionHeader('Marital Status', 'Select your current status'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _maritalOptions.map((status) {
                        final isSel = _controller.maritalStatus == status;
                        return ChoiceChip(
                          label: Text(status),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) setState(() => _controller.maritalStatus = status);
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
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Bottom Save & Continue Action
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: CustomButton(
                text: _isSaving ? 'Saving...' : 'Save & Continue',
                onPressed: _isSaving
                    ? () {}
                    : () async {
                        setState(() => _isSaving = true);
                        _controller.profession = _professionCtrl.text.trim();
                        _controller.location = _locationCtrl.text.trim();
                        await _controller.completeBasicInfo();
                        if (mounted) {
                          setState(() => _isSaving = false);
                          Navigator.of(context).pop();
                        }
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

  Future<void> _pickImage(int slotIndex, ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        int activeIndex = slotIndex;
        setState(() {
          if (slotIndex < _controller.photos.length) {
            _controller.photos[slotIndex] = pickedFile.path;
          } else {
            _controller.photos.add(pickedFile.path);
            activeIndex = _controller.photos.length - 1;
          }
          _uploadingSlots.add(activeIndex);
        });

        final uploadedUrl = await _controller.uploadPhotoIfLocal(pickedFile.path);
        if (mounted) {
          setState(() {
            _uploadingSlots.remove(activeIndex);
            if (uploadedUrl != null && uploadedUrl.isNotEmpty && activeIndex < _controller.photos.length) {
              _controller.photos[activeIndex] = uploadedUrl;
            }
          });
          if (uploadedUrl == null || uploadedUrl.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Photo selected locally, will retry upload on save.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to select image: ${e.toString()}')),
        );
      }
    }
  }

  void _showImageSourceDialog(int slotIndex) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload Profile Photo',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose a clear, modest photo of yourself',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE8EF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.photo_library_rounded, color: AppColors.rosePink),
                ),
                title: Text(
                  'Choose from Gallery',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(slotIndex, ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE8EF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: AppColors.rosePink),
                ),
                title: Text(
                  'Take Photo with Camera',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(slotIndex, ImageSource.camera);
                },
              ),
              if (slotIndex < _controller.photos.length) ...[
                const Divider(height: 24),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626)),
                  ),
                  title: Text(
                    'Remove Photo',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    setState(() {
                      _controller.photos.removeAt(slotIndex);
                    });
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoGrid() {
    return Row(
      children: [
        // Main Photo Slot (Slot 0)
        Expanded(
          flex: 4,
          child: _buildPhotoSlot(
            index: 0,
            isPrimary: true,
            label: 'Primary Photo',
          ),
        ),
        const SizedBox(width: 12),
        // Secondary Photo Slot 1
        Expanded(
          flex: 3,
          child: _buildPhotoSlot(
            index: 1,
            isPrimary: false,
            label: 'Photo 2',
          ),
        ),
        const SizedBox(width: 12),
        // Secondary Photo Slot 2
        Expanded(
          flex: 3,
          child: _buildPhotoSlot(
            index: 2,
            isPrimary: false,
            label: 'Photo 3',
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoSlot({
    required int index,
    required bool isPrimary,
    required String label,
  }) {
    final hasPhoto = index < _controller.photos.length && _controller.photos[index].isNotEmpty;
    final photoPath = hasPhoto ? _controller.photos[index] : null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showImageSourceDialog(index),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasPhoto ? AppColors.rosePink : const Color(0xFFF1E4E8),
              width: hasPhoto ? 1.8 : 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4C081B).withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: hasPhoto
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      // Image Display (File or Network with URL normalization)
                      SafeImage.networkOrFile(
                        photoPath!,
                        fit: BoxFit.cover,
                        fallbackWidget: const Center(
                          child: Icon(Icons.broken_image_rounded, color: AppColors.mutedText),
                        ),
                      ),
                      if (_uploadingSlots.contains(index))
                        Container(
                          color: Colors.black.withValues(alpha: 0.35),
                          child: const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      // Primary Badge / Change Overlay Icon
                      Positioned(
                        bottom: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                        ),
                      ),
                      if (isPrimary)
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBurgundy.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Main',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: isPrimary ? 44 : 36,
                        height: isPrimary ? 44 : 36,
                        decoration: BoxDecoration(
                          color: isPrimary
                              ? AppColors.rosePink.withValues(alpha: 0.12)
                              : const Color(0xFFF8F0F3),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isPrimary ? Icons.add_a_photo_rounded : Icons.add_rounded,
                          color: isPrimary ? AppColors.rosePink : AppColors.mutedText,
                          size: isPrimary ? 22 : 20,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        style: GoogleFonts.inter(
                          fontSize: isPrimary ? 13 : 11.5,
                          fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
                          color: isPrimary ? const Color(0xFF330410) : AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildBlurPrivacyToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1E4E8)),
      ),
      child: Row(
        children: [
          const Icon(Icons.visibility_off_rounded, color: AppColors.rosePink, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Blur photos for modesty',
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
                ),
                Text(
                  'Photos unlock only when you accept a match',
                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
                ),
              ],
            ),
          ),
          Switch(
            value: _controller.isPhotoBlurred,
            activeColor: AppColors.rosePink,
            onChanged: (val) {
              setState(() => _controller.isPhotoBlurred = val);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSelectCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFDE8EF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.rosePink : const Color(0xFFF1E4E8),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: isSelected ? AppColors.rosePink : AppColors.mutedText, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isSelected ? const Color(0xFF4C081B) : const Color(0xFF0F172A),
              ),
            ),
            Text(
              subtitle,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isSelected ? AppColors.rosePink : AppColors.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
