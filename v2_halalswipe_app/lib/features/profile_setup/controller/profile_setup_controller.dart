import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/services/service_locator.dart';
import '../../../../core/services/storage_service.dart';
import '../../profile/data/user_repository.dart';

class ProfileSetupController extends ChangeNotifier {
  static final ProfileSetupController _instance = ProfileSetupController._internal();
  factory ProfileSetupController() => _instance;
  ProfileSetupController._internal();

  final UserRepository _userRepository = UserRepository(ServiceLocator.networkCaller);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool hasLoadedProfile = false;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Step 1: Basic Info
  String fullName = 'User';
  List<String> photos = [];
  bool isPhotoBlurred = false;
  String gender = 'Brother'; // 'Brother' | 'Sister'
  DateTime? birthDate = DateTime(1998, 5, 15);

  int get age {
    if (birthDate == null) return 25;
    final now = DateTime.now();
    int calculated = now.year - birthDate!.year;
    if (now.month < birthDate!.month || (now.month == birthDate!.month && now.day < birthDate!.day)) {
      calculated--;
    }
    return calculated > 0 ? calculated : 25;
  }
  int heightCm = 175;
  String education = 'Bachelor\'s Degree';
  String profession = 'Software Engineer';
  String maritalStatus = 'Never Married';
  String location = '';

  // Step 2: Lifestyle & Values
  String livingArrangement = 'With Family';
  List<String> languages = ['English', 'Arabic'];
  List<String> interests = ['Islamic Lectures', 'Reading', 'Travel', 'Fitness'];
  String dietPreference = 'Strictly Halal';
  String smokePreference = 'Never';

  // Step 3: Deen & Practice
  String prayerFrequency = 'Always (5 Times Daily)';
  String fastingPractice = 'Ramadan & Sunnah Fasting';
  String modestyPractice = 'Modest & Practicing'; // Beard for brother / Hijab for sister
  String quranHabit = 'Daily Reader';
  String religiousPracticeLevel = 'Very Practicing';

  // Step 4: Looking For
  String marriageTimeline = 'Within 6 Months';
  RangeValues ageRangePreference = const RangeValues(21, 28);
  RangeValues heightRangePreference = const RangeValues(155, 185);
  String relocationWillingness = 'Open to Discussion';
  String waliInvolvement = 'Involved from the Beginning';

  // Step 5: Dealbreakers
  List<String> activeDealbreakers = [
    'Smoking / Vaping',
    'Irregular Salah',
    'No Relocation',
  ];

  // Step 6: Verification
  bool isSelfieVerified = false;
  String waliName = '';
  String waliRelation = 'Father';
  String waliPhone = '';
  String verificationStatus = 'UNVERIFIED'; // 'UNVERIFIED', 'PENDING_REVIEW', 'APPROVED', 'REJECTED'
  String? rejectionReason;

  // Halal Privacy & Safety Settings
  bool isWaliSupervisionActive = true;
  bool isIncognitoMode = false;
  bool showInDiscovery = true;
  bool showLastActive = true;

  // Step Completion Flags
  bool isBasicInfoDone = false;
  bool isLifestyleDone = false;
  bool isDeenDone = false;
  bool isLookingForDone = false;
  bool isDealbreakersDone = false;
  bool isVerificationDone = false;

  double get progressPercentage {
    int count = 0;
    if (isBasicInfoDone) count++;
    if (isLifestyleDone) count++;
    if (isDeenDone) count++;
    if (isLookingForDone) count++;
    if (isDealbreakersDone) count++;
    if (isVerificationDone) count++;
    return count / 6.0;
  }

  int get completedCount {
    int count = 0;
    if (isBasicInfoDone) count++;
    if (isLifestyleDone) count++;
    if (isDeenDone) count++;
    if (isLookingForDone) count++;
    if (isDealbreakersDone) count++;
    if (isVerificationDone) count++;
    return count;
  }

  void reset() {
    hasLoadedProfile = false;
    _isLoading = false;
    _errorMessage = null;
    fullName = 'User';
    photos = [];
    isPhotoBlurred = false;
    gender = 'Brother';
    birthDate = DateTime(1998, 5, 15);
    heightCm = 175;
    education = 'Bachelor\'s Degree';
    profession = 'Software Engineer';
    maritalStatus = 'Never Married';
    location = '';
    livingArrangement = 'With Family';
    languages = ['English', 'Arabic'];
    interests = ['Islamic Lectures', 'Reading', 'Travel', 'Fitness'];
    dietPreference = 'Strictly Halal';
    smokePreference = 'Never';
    prayerFrequency = 'Always (5 Times Daily)';
    fastingPractice = 'Ramadan & Sunnah Fasting';
    modestyPractice = 'Modest & Practicing';
    quranHabit = 'Daily Reader';
    religiousPracticeLevel = 'Very Practicing';
    marriageTimeline = 'Within 6 Months';
    ageRangePreference = const RangeValues(21, 28);
    heightRangePreference = const RangeValues(155, 185);
    relocationWillingness = 'Open to Discussion';
    waliInvolvement = 'Involved from the Beginning';
    activeDealbreakers = ['Smoking / Vaping', 'Irregular Salah', 'No Relocation'];
    isSelfieVerified = false;
    waliName = '';
    waliRelation = 'Father';
    waliPhone = '';
    verificationStatus = 'UNVERIFIED';
    rejectionReason = null;
    isWaliSupervisionActive = true;
    isIncognitoMode = false;
    showInDiscovery = true;
    showLastActive = true;
    isBasicInfoDone = false;
    isLifestyleDone = false;
    isDeenDone = false;
    isLookingForDone = false;
    isDealbreakersDone = false;
    isVerificationDone = false;
    notifyListeners();
  }

  void applyProfileJson(Map<String, dynamic> data) {
    final String? uId = data['userId']?.toString() ?? data['_id']?.toString() ?? data['id']?.toString();
    if (uId != null && uId.isNotEmpty) {
      StorageService().saveUserId(uId);
    }
    final String rawGender = (data['gender']?.toString() ?? '').toUpperCase();
    if (rawGender == 'FEMALE' || rawGender == 'SISTER') {
      gender = 'Sister';
      StorageService().saveUserGender('Sister');
    } else if (rawGender == 'MALE' || rawGender == 'BROTHER') {
      gender = 'Brother';
      StorageService().saveUserGender('Brother');
    }
    if (data['fullName'] != null) {
      fullName = data['fullName'].toString();
      if (data['profession'] != null) profession = data['profession'];
      if (data['educationLevel'] != null) education = data['educationLevel'];
      if (data['education'] != null) education = data['education'];
      if (data['maritalStatus'] != null) maritalStatus = data['maritalStatus'];
      final String? rawCity = data['city']?.toString().trim();
      final String? rawCountry = data['country']?.toString().trim();
      final String? rawLoc = data['location']?.toString().trim();
      if (rawLoc != null && rawLoc.isNotEmpty && rawLoc.toLowerCase() != 'not set') {
        location = rawLoc;
      } else if (rawCity != null && rawCity.isNotEmpty && rawCity.toLowerCase() != 'not set') {
        location = (rawCountry != null && rawCountry.isNotEmpty && rawCountry.toLowerCase() != 'not set')
            ? '$rawCity, $rawCountry'
            : rawCity;
      }
      if (data['heightCm'] != null) heightCm = (data['heightCm'] as num).toInt();
      if (data['photos'] != null) photos = List<String>.from(data['photos']);
      if (data['blurredPhotos'] != null) isPhotoBlurred = data['blurredPhotos'];

      if (data['dateOfBirth'] != null) {
        try {
          birthDate = DateTime.parse(data['dateOfBirth'].toString());
        } catch (_) {}
      }

      // Lifestyle
      if (data['livingArrangement'] != null) livingArrangement = data['livingArrangement'];
      if (data['languages'] != null) languages = List<String>.from(data['languages']);
      if (data['interests'] != null) interests = List<String>.from(data['interests']);
      if (data['dietPreference'] != null) dietPreference = data['dietPreference'];
      if (data['smokePreference'] != null) smokePreference = data['smokePreference'];

      // Deen
      if (data['prayerFrequency'] != null) prayerFrequency = data['prayerFrequency'];
      if (data['fastingPractice'] != null) fastingPractice = data['fastingPractice'];
      if (data['modestyPractice'] != null) modestyPractice = data['modestyPractice'];
      if (data['quranHabit'] != null) quranHabit = data['quranHabit'];
      if (data['practicingLevel'] != null) religiousPracticeLevel = data['practicingLevel'];

      // Intentions
      if (data['marriageTimeline'] != null) marriageTimeline = data['marriageTimeline'];
      if (data['relocationWillingness'] != null) relocationWillingness = data['relocationWillingness'];
      if (data['waliInvolvement'] != null) waliInvolvement = data['waliInvolvement'];

      // Dealbreakers
      if (data['dealbreakers'] != null && (data['dealbreakers'] as List).isNotEmpty) {
        activeDealbreakers = List<String>.from(data['dealbreakers']);
      }

      // Verification & Wali
      verificationStatus = (data['verificationStatus'] as String?)?.toUpperCase() ?? 'UNVERIFIED';
      rejectionReason = data['rejectionReason'] as String?;
      if (data['isSelfieVerified'] == true || verificationStatus == 'APPROVED') isSelfieVerified = true;
      if (data['waliName'] != null) waliName = data['waliName'];
      if (data['waliRelationship'] != null) waliRelation = data['waliRelationship'];
      if (data['waliPhone'] != null) waliPhone = data['waliPhone'];

      // Privacy
      if (data['isWaliSupervisionActive'] != null) {
        isWaliSupervisionActive = data['isWaliSupervisionActive'];
      }
      if (data['isIncognitoMode'] != null) {
        isIncognitoMode = data['isIncognitoMode'];
      }
      if (data['showInDiscovery'] != null) {
        showInDiscovery = data['showInDiscovery'];
      }
      if (data['showLastActive'] != null) {
        showLastActive = data['showLastActive'];
      }

      final List completed = data['completedSteps'] ?? [];
      isBasicInfoDone = completed.contains('basic_info') || (data['wizardStepCompleted'] ?? 0) >= 1;
      isLifestyleDone = completed.contains('lifestyle') || (data['wizardStepCompleted'] ?? 0) >= 2;
      isDeenDone = completed.contains('deen') || (data['wizardStepCompleted'] ?? 0) >= 3;
      isLookingForDone = completed.contains('intentions') || (data['wizardStepCompleted'] ?? 0) >= 4;
      isDealbreakersDone = completed.contains('dealbreakers') || (data['wizardStepCompleted'] ?? 0) >= 5;
      isVerificationDone = completed.contains('verification') || (data['wizardStepCompleted'] ?? 0) >= 6;
    }
    hasLoadedProfile = true;
  }

  Future<void> ensureProfileLoaded() async {
    final cachedGender = StorageService().getUserGender();
    if (!hasLoadedProfile && cachedGender != null && cachedGender.isNotEmpty) {
      gender = cachedGender;
    }
    if (!hasLoadedProfile) {
      await fetchProfileData();
    }
  }

  // Fetch initial profile data from backend if already saved
  Future<void> fetchProfileData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _userRepository.getProfile();
      if (res.isSuccess && res.data != null) {
        final rawData = res.data!['data'] ?? res.data!;
        if (rawData is Map) {
          applyProfileJson(Map<String, dynamic>.from(rawData));
        }
      }
    } catch (_) {}

    _isLoading = false;
    notifyListeners();
  }

  // Privacy update
  Future<bool> updatePrivacySettings({
    bool? isWaliActive,
    bool? isBlurred,
    bool? isIncognito,
    bool? isDiscoveryVisible,
    bool? isLastActiveVisible,
  }) async {
    if (isWaliActive != null) isWaliSupervisionActive = isWaliActive;
    if (isBlurred != null) isPhotoBlurred = isBlurred;
    if (isIncognito != null) isIncognitoMode = isIncognito;
    if (isDiscoveryVisible != null) showInDiscovery = isDiscoveryVisible;
    if (isLastActiveVisible != null) showLastActive = isLastActiveVisible;
    notifyListeners();

    try {
      final res = await _userRepository.updatePrivacy({
        'isWaliSupervisionActive': isWaliSupervisionActive,
        'blurredPhotos': isPhotoBlurred,
        'isIncognitoMode': isIncognitoMode,
        'showInDiscovery': showInDiscovery,
        'showLastActive': showLastActive,
      });
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }

  Future<String?> uploadPhotoIfLocal(String pathOrUrl) async {
    final trimmed = pathOrUrl.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('/uploads/')) {
      return trimmed;
    }

    final cleanPath = trimmed.startsWith('file://') ? trimmed.replaceFirst('file://', '') : trimmed;
    final file = File(cleanPath);
    if (!await file.exists()) return null;

    final bytes = await file.readAsBytes();
    final base64String = base64Encode(bytes);
    final rawExt = cleanPath.split('.').last.toLowerCase();
    final ext = (rawExt == 'png' || rawExt == 'webp' || rawExt == 'jpeg' || rawExt == 'jpg')
        ? rawExt
        : 'jpg';

    final res = await _userRepository.uploadMedia(
      base64Data: 'data:image/$ext;base64,$base64String',
      extension: ext,
    );

    if (res.isSuccess && res.data != null) {
      final url = res.data!['url']?.toString() ??
          (res.data!['data'] is Map ? res.data!['data']['url']?.toString() : null);
      if (url != null && url.isNotEmpty) {
        return url;
      }
    }
    return null;
  }

  // 1. Basic Info
  Future<bool> completeBasicInfo() async {
    isBasicInfoDone = true;
    hasLoadedProfile = true;
    await StorageService().saveUserGender(gender);

    // Ensure every picked local photo is uploaded to the server before saving profile
    final List<String> uploadedPhotos = [];
    for (final p in photos) {
      try {
        final remoteUrl = await uploadPhotoIfLocal(p);
        if (remoteUrl != null && remoteUrl.isNotEmpty) {
          uploadedPhotos.add(remoteUrl);
        }
      } catch (_) {}
    }
    if (uploadedPhotos.isNotEmpty) {
      photos = uploadedPhotos;
    }
    notifyListeners();

    try {
      final locParts = location
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final res = await _userRepository.updateBasicInfo({
        'gender': gender,
        'birthDate': birthDate?.toIso8601String().split('T').first,
        'heightCm': heightCm,
        'education': education,
        'profession': profession,
        'maritalStatus': maritalStatus,
        'location': location.trim(),
        if (locParts.isNotEmpty) 'city': locParts.first,
        if (locParts.length > 1) 'country': locParts.sublist(1).join(', '),
        'photos': photos
            .where((p) =>
                p.startsWith('http://') || p.startsWith('https://') || p.startsWith('/uploads/'))
            .toList(),
        'isPhotoBlurred': isPhotoBlurred,
      });
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }

  // 2. Lifestyle & Values
  Future<bool> completeLifestyle() async {
    isLifestyleDone = true;
    notifyListeners();

    try {
      final res = await _userRepository.updateLifestyle({
        'livingArrangement': livingArrangement,
        'languages': languages,
        'interests': interests,
        'dietPreference': dietPreference,
        'smokePreference': smokePreference,
      });
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }

  // 3. Deen & Practice
  Future<bool> completeDeen() async {
    isDeenDone = true;
    notifyListeners();

    try {
      final res = await _userRepository.updateDeen({
        'prayerFrequency': prayerFrequency,
        'fastingPractice': fastingPractice,
        'modestyPractice': modestyPractice,
        'quranHabit': quranHabit,
        'religiousPracticeLevel': religiousPracticeLevel,
      });
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }

  // 4. Intentions & Looking For
  Future<bool> completeLookingFor() async {
    isLookingForDone = true;
    notifyListeners();

    try {
      final res = await _userRepository.updateIntentions({
        'marriageTimeline': marriageTimeline,
        'ageRangePreference': {
          'min': ageRangePreference.start.round(),
          'max': ageRangePreference.end.round(),
        },
        'heightRangePreference': {
          'min': heightRangePreference.start.round(),
          'max': heightRangePreference.end.round(),
        },
        'relocationWillingness': relocationWillingness,
        'waliInvolvement': waliInvolvement,
      });
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }

  // 5. Dealbreakers
  Future<bool> completeDealbreakers() async {
    isDealbreakersDone = true;
    notifyListeners();

    try {
      final res = await _userRepository.updateDealbreakers({
        'dealbreakers': activeDealbreakers,
      });
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }

  // 6. Verification
  Future<bool> completeVerification() async {
    isVerificationDone = true;
    verificationStatus = 'PENDING_REVIEW';
    rejectionReason = null;
    notifyListeners();

    try {
      final res = await _userRepository.verifyProfile({
        'isSelfieVerified': true,
        'waliName': waliName,
        'waliRelation': waliRelation,
        'waliPhone': waliPhone,
      });
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }

  // Final Complete
  Future<bool> completeEntireSetup() async {
    try {
      final res = await _userRepository.completeSetup();
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }
}
