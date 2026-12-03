import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../routes/app_routes.dart';
import '../../../../core/services/service_locator.dart';
import '../../profile/data/user_repository.dart';
import '../controller/profile_setup_controller.dart';

class VerificationPage extends StatefulWidget {
  final String? rejectionReason;
  final bool isRejected;

  const VerificationPage({
    super.key,
    this.rejectionReason,
    this.isRejected = false,
  });

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final _controller = ProfileSetupController();
  final _userRepo = UserRepository(ServiceLocator.networkCaller);
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _nidNumberController = TextEditingController();
  String _selectedDocType = 'DRIVERS_LICENSE'; // 'DRIVERS_LICENSE' | 'PASSPORT' | 'STATE_ID'
  String? _idErrorText;

  static const List<String> _dummyWords = [
    'TEST',
    'FAKE',
    'DUMMY',
    'SAMPLE',
    'NONE',
    'NULL',
    'ADMIN',
    'QWERTY',
    'ASDF',
  ];

  bool get _isPassport => _selectedDocType == 'PASSPORT';

  String get _docDisplayLabel {
    switch (_selectedDocType) {
      case 'PASSPORT':
        return 'Passport';
      case 'STATE_ID':
        return 'State ID';
      default:
        return "US Driver's License";
    }
  }

  String get _idHintText {
    switch (_selectedDocType) {
      case 'PASSPORT':
        return 'Enter Passport Number (e.g. A12345678)';
      case 'STATE_ID':
        return 'Enter State ID Number (e.g. S1234567)';
      default:
        return "Enter Driver's License Number (e.g. D1234567)";
    }
  }

  String? _validateIdNumber(String raw) {
    final normalized = raw.trim().toUpperCase();
    if (normalized.isEmpty) {
      return 'Please enter your $_docDisplayLabel number.';
    }
    final compact = normalized.replaceAll(RegExp(r'[\s-]'), '');

    if (_isPassport) {
      if (!RegExp(r'^[A-Z0-9]{6,9}$').hasMatch(compact)) {
        return 'Passport number must be 6–9 letters/numbers (e.g. A12345678).';
      }
    } else {
      if (!RegExp(r'^[A-Z0-9-]{6,16}$').hasMatch(normalized) ||
          compact.length < 6 ||
          compact.length > 16) {
        return '$_docDisplayLabel number must be 6–16 alphanumeric characters.';
      }
    }

    if (!RegExp(r'\d').hasMatch(compact)) {
      return 'ID number must include at least one digit.';
    }

    if (RegExp(r'^(.)\1+$').hasMatch(compact)) {
      return 'Repeated digits like "333333" are not accepted.';
    }

    if (compact.split('').toSet().length < 3) {
      return 'Please enter a real government-issued ID number.';
    }

    const sequences = [
      '0123456789',
      '9876543210',
      'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
      'ZYXWVUTSRQPONMLKJIHGFEDCBA',
    ];
    if (sequences.any((s) => s.contains(compact))) {
      return 'Sequential placeholder numbers are not accepted.';
    }

    if (_dummyWords.any((w) => compact.contains(w))) {
      return 'Placeholder or test ID numbers are not accepted.';
    }

    return null;
  }

  // Local file paths
  String? _nidFrontPath;
  String? _nidBackPath;
  String? _liveSelfiePath;

  // Uploaded remote URLs
  String? _nidFrontUrl;
  String? _nidBackUrl;
  String? _liveSelfieUrl;

  // Loading states for individual uploads
  bool _isUploadingFront = false;
  bool _isUploadingBack = false;
  bool _isUploadingSelfie = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nidNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickImageDoc({
    required String type, // 'front', 'back', 'selfie'
    required ImageSource source,
    CameraDevice preferredCamera = CameraDevice.rear,
  }) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        preferredCameraDevice: preferredCamera,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 85,
      );

      if (file == null) return;

      setState(() {
        if (type == 'front') {
          _nidFrontPath = file.path;
          _isUploadingFront = true;
        } else if (type == 'back') {
          _nidBackPath = file.path;
          _isUploadingBack = true;
        } else if (type == 'selfie') {
          _liveSelfiePath = file.path;
          _isUploadingSelfie = true;
        }
      });

      // Convert to base64 & upload to backend
      final bytes = await File(file.path).readAsBytes();
      final base64String = base64Encode(bytes);
      final extension = file.path.split('.').last.toLowerCase();

      final res = await _userRepo.uploadMedia(
        base64Data: 'data:image/$extension;base64,$base64String',
        extension: extension.isNotEmpty ? extension : 'jpg',
      );

      if (mounted) {
        String? uploadedUrl;
        if (res.data != null) {
          if (res.data!['url'] != null) {
            uploadedUrl = res.data!['url'] as String?;
          } else if (res.data!['data'] != null && res.data!['data'] is Map) {
            uploadedUrl = res.data!['data']['url'] as String?;
          }
        }

        if (res.isSuccess && uploadedUrl != null && uploadedUrl.isNotEmpty) {
          setState(() {
            if (type == 'front') {
              _nidFrontUrl = uploadedUrl;
            } else if (type == 'back') {
              _nidBackUrl = uploadedUrl;
            } else if (type == 'selfie') {
              _liveSelfieUrl = uploadedUrl;
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                type == 'front'
                    ? (_isPassport
                        ? 'Passport bio page uploaded successfully'
                        : '$_docDisplayLabel front photo uploaded successfully')
                    : type == 'back'
                        ? '$_docDisplayLabel back photo uploaded successfully'
                        : 'Live selfie uploaded successfully',
              ),
              backgroundColor: const Color(0xFF10B981),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                (res.message != null && res.message!.isNotEmpty)
                    ? res.message!
                    : 'Upload failed. Please tap again to retry.',
              ),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to capture/upload photo: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          if (type == 'front') _isUploadingFront = false;
          if (type == 'back') _isUploadingBack = false;
          if (type == 'selfie') _isUploadingSelfie = false;
        });
      }
    }
  }

  void _showImageSourceSheet({required String type}) {
    final bool isSelfie = type == 'selfie';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isSelfie ? 'Take Live Facial Selfie' : 'Choose Document Photo',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE8EF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF8C1436)),
                  ),
                  title: Text(
                    isSelfie ? 'Open Front Camera' : 'Take Photo with Camera',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    isSelfie ? 'Take a clear, well-lit selfie now' : 'Capture your ID clearly',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImageDoc(
                      type: type,
                      source: ImageSource.camera,
                      preferredCamera: isSelfie ? CameraDevice.front : CameraDevice.rear,
                    );
                  },
                ),
                if (!isSelfie)
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.photo_library_rounded, color: Color(0xFF334155)),
                    ),
                    title: Text(
                      'Choose from Gallery',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    subtitle: Text(
                      'Select an existing image from phone',
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImageDoc(type: type, source: ImageSource.gallery);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<String?> _ensureUploaded(String? currentUrl, String? localPath) async {
    if (currentUrl != null && currentUrl.isNotEmpty) {
      return currentUrl;
    }
    if (localPath == null) return null;
    final file = File(localPath);
    if (!file.existsSync()) return null;

    try {
      final bytes = await file.readAsBytes();
      final base64String = base64Encode(bytes);
      final extension = localPath.split('.').last.toLowerCase();

      final res = await _userRepo.uploadMedia(
        base64Data: 'data:image/$extension;base64,$base64String',
        extension: extension.isNotEmpty ? extension : 'jpg',
      );

      if (res.data != null) {
        if (res.data!['url'] != null) {
          return res.data!['url'] as String?;
        } else if (res.data!['data'] != null && res.data!['data'] is Map) {
          return res.data!['data']['url'] as String?;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> _handleSubmit() async {
    final idNum = _nidNumberController.text.trim().toUpperCase();
    final validationError = _validateIdNumber(idNum);
    if (validationError != null) {
      setState(() => _idErrorText = validationError);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(validationError),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_nidFrontPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isPassport
                ? 'Please select or capture your Passport photo (bio) page'
                : 'Please select or capture the front of your $_docDisplayLabel',
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_isPassport && _nidBackPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select or capture the back of your $_docDisplayLabel'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_liveSelfiePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please take a live selfie with your front camera'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      // Auto-upload if photo was captured locally but URL is not yet populated
      String? front = _nidFrontUrl;
      if (front == null || front.isEmpty) {
        front = await _ensureUploaded(front, _nidFrontPath);
        if (mounted && front != null) {
          setState(() => _nidFrontUrl = front);
        }
      }

      String? back = _isPassport ? null : _nidBackUrl;
      if (!_isPassport && (back == null || back.isEmpty) && _nidBackPath != null) {
        back = await _ensureUploaded(back, _nidBackPath);
        if (mounted && back != null) {
          setState(() => _nidBackUrl = back);
        }
      }

      String? selfie = _liveSelfieUrl;
      if (selfie == null || selfie.isEmpty) {
        selfie = await _ensureUploaded(selfie, _liveSelfiePath);
        if (mounted && selfie != null) {
          setState(() => _liveSelfieUrl = selfie);
        }
      }

      if (front == null || front.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not upload $_docDisplayLabel photo. Please tap and choose again.'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      if (selfie == null || selfie.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not upload live selfie. Please retake photo.'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      final payload = <String, dynamic>{
        'idDocumentType': _selectedDocType,
        'idIssuingCountry': 'US',
        'idNumber': idNum,
        'nidNumber': idNum,
        'idFrontImage': front,
        'nidFrontImage': front,
        'liveSelfieImage': selfie,
        'waliName': _controller.waliName,
        'waliRelation': _controller.waliRelation,
        'waliPhone': _controller.waliPhone,
      };
      if (!_isPassport && back != null && back.isNotEmpty) {
        payload['idBackImage'] = back;
        payload['nidBackImage'] = back;
      }

      final res = await _userRepo.submitVerification(payload);

      if (res.isSuccess) {
        _controller.completeVerification();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Identity documents submitted for Admin review.'),
              backgroundColor: Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
            ),
          );
          // Lock screen and route to UnderReview
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.underReview,
            (route) => false,
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                (res.message != null && res.message!.isNotEmpty)
                    ? res.message!
                    : 'Submission failed. Please check network.',
              ),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit verification: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF9),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.arrow_back_ios_rounded,
                      color: Color(0xFF0F172A),
                      size: 22,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),

                    // Shield Badge
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFFDE8EF),
                        ),
                        child: Center(
                          child: Container(
                            width: 62,
                            height: 62,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFF7CAD7),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.shield_rounded,
                                color: Color(0xFF8C1436),
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Title
                    Text(
                      'Identity Verification',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0A101D),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      widget.isRejected
                          ? 'Your previous submission was not approved. Please review the reason below and submit clear, accurate documents.'
                          : "Please provide a valid US Driver's License, Passport, or State ID along with a live selfie. Every profile is verified before entering discovery.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        color: widget.isRejected ? const Color(0xFFE11D48) : const Color(0xFF64748B),
                        height: 1.45,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 18),

                    if (widget.isRejected && widget.rejectionReason != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1F2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFECDD3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.error_outline_rounded, size: 18, color: Color(0xFFBE123C)),
                                const SizedBox(width: 8),
                                Text(
                                  'Reason for Rejection:',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFBE123C),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              widget.rejectionReason!,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: const Color(0xFF881337),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Document Type Selector
                    Row(
                      children: [
                        for (final option in const [
                          ('DRIVERS_LICENSE', "Driver's License"),
                          ('PASSPORT', 'Passport'),
                          ('STATE_ID', 'State ID'),
                        ])
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedDocType = option.$1;
                                    if (_nidNumberController.text.trim().isNotEmpty) {
                                      _idErrorText = _validateIdNumber(_nidNumberController.text);
                                    }
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                                  decoration: BoxDecoration(
                                    color: _selectedDocType == option.$1
                                        ? const Color(0xFF7A0F2B)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _selectedDocType == option.$1
                                          ? const Color(0xFF7A0F2B)
                                          : const Color(0xFFEEDFE2),
                                    ),
                                  ),
                                  child: Text(
                                    option.$2,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _selectedDocType == option.$1
                                          ? Colors.white
                                          : const Color(0xFF475569),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Government ID Number Input (Alphanumeric)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _idErrorText != null
                              ? const Color(0xFFE11D48)
                              : const Color(0xFFF1E6EA),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: TextField(
                        controller: _nidNumberController,
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.characters,
                        onChanged: (val) {
                          setState(() {
                            _idErrorText = val.trim().isEmpty ? null : _validateIdNumber(val);
                          });
                        },
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: const Color(0xFF0F172A),
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          icon: const Icon(Icons.credit_card_outlined, color: Color(0xFF8C1436), size: 20),
                          hintText: _idHintText,
                          hintStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF94A3B8)),
                        ),
                      ),
                    ),
                    if (_idErrorText != null) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            _idErrorText!,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFFE11D48),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // 1. Document Front / Passport Bio Page Card
                    _buildVerificationCard(
                      icon: Icons.badge_outlined,
                      title: _isPassport
                          ? 'Passport Photo Page (Bio Page)'
                          : '$_docDisplayLabel (Front Side)',
                      subtitle: _isUploadingFront
                          ? 'Uploading document to server...'
                          : (_nidFrontUrl != null
                              ? 'Uploaded and ready ✓'
                              : (_nidFrontPath != null
                                  ? 'Selected (Ready to upload)'
                                  : (_isPassport
                                      ? 'Tap to capture / upload passport bio page'
                                      : 'Tap to capture / upload front side'))),
                      isVerified: _nidFrontUrl != null,
                      isLoading: _isUploadingFront,
                      previewPath: _nidFrontPath,
                      onTap: () => _showImageSourceSheet(type: 'front'),
                    ),
                    const SizedBox(height: 12),

                    // 2. Document Back Card (Shown for Driver's License & State ID; omitted for Passport)
                    if (!_isPassport) ...[
                      _buildVerificationCard(
                        icon: Icons.flip_to_back_rounded,
                        title: '$_docDisplayLabel (Back Side)',
                        subtitle: _isUploadingBack
                            ? 'Uploading document to server...'
                            : (_nidBackUrl != null
                                ? 'Uploaded and ready ✓'
                                : (_nidBackPath != null
                                    ? 'Selected (Ready to upload)'
                                    : 'Tap to capture / upload back side (Required)')),
                        isVerified: _nidBackUrl != null,
                        isLoading: _isUploadingBack,
                        previewPath: _nidBackPath,
                        onTap: () => _showImageSourceSheet(type: 'back'),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // 3. Live Facial Selfie Card
                    _buildVerificationCard(
                      icon: Icons.camera_alt_outlined,
                      title: 'Live Camera Selfie',
                      subtitle: _isUploadingSelfie
                          ? 'Uploading facial photo...'
                          : (_liveSelfieUrl != null
                              ? 'Selfie uploaded and ready ✓'
                              : (_liveSelfiePath != null
                                  ? 'Captured (Ready to upload)'
                                  : 'Take live photo with front camera')),
                      isVerified: _liveSelfieUrl != null,
                      isLoading: _isUploadingSelfie,
                      previewPath: _liveSelfiePath,
                      isSelfie: true,
                      onTap: () => _showImageSourceSheet(type: 'selfie'),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Submit Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8C1436),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          'Submit for Verification',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '100% Confidential & Encrypted',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isVerified,
    required bool isLoading,
    required VoidCallback onTap,
    String? previewPath,
    bool isSelfie = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isVerified ? const Color(0xFFD1FAE5) : const Color(0xFFF1E6EA),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4C081B).withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                if (previewPath != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 46,
                      height: 46,
                      child: Image.file(
                        File(previewPath),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF1F5F9),
                          child: const Icon(Icons.broken_image, size: 20),
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isVerified ? const Color(0xFFECFDF5) : const Color(0xFFFDE8EF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: isVerified ? const Color(0xFF059669) : const Color(0xFF8C1436),
                      size: 22,
                    ),
                  ),
                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          color: const Color(0xFF0F172A),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          color: isVerified ? const Color(0xFF059669) : const Color(0xFF64748B),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                if (isLoading)
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF8C1436)),
                  )
                else if (isVerified)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF10B981),
                    size: 24,
                  )
                else
                  Icon(
                    isSelfie ? Icons.camera_alt_outlined : Icons.add_a_photo_outlined,
                    color: const Color(0xFF8C1436),
                    size: 22,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
