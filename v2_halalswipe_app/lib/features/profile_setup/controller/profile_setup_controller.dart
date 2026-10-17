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
  String location = 'Dhaka, Bangladesh';

  // Step 2: Lifestyle & Values
  String livingArrangement = 'With Family';
  List<String> languages = ['English', 'Bengali'];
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

  // Fetch initial profile data from backend if already saved
  Future<void> fetchProfileData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _userRepository.getProfile();
      if (res.isSuccess && res.data != null) {
        final data = res.data!['data'] ?? res.data!;
        final String? uId = data['userId']?.toString() ?? data['_id']?.toString() ?? data['id']?.toString();
        if (uId != null && uId.isNotEmpty) {
          StorageService().saveUserId(uId);
        }
        if (data['fullName'] != null) {
          fullName = data['fullName'].toString();
          if (data['gender'] == 'FEMALE') gender = 'Sister';
          if (data['gender'] == 'MALE') gender = 'Brother';
          if (data['profession'] != null) profession = data['profession'];
          if (data['educationLevel'] != null) education = data['educationLevel'];
          if (data['education'] != null) education = data['education'];
          if (data['maritalStatus'] != null) maritalStatus = data['maritalStatus'];
          if (data['city'] != null && data['city'] != 'Not Set') location = data['city'];
          if (data['location'] != null) location = data['location'];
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

          final List completed = data['completedSteps'] ?? [];
          isBasicInfoDone = completed.contains('basic_info') || (data['wizardStepCompleted'] ?? 0) >= 1;
          isLifestyleDone = completed.contains('lifestyle') || (data['wizardStepCompleted'] ?? 0) >= 2;
          isDeenDone = completed.contains('deen') || (data['wizardStepCompleted'] ?? 0) >= 3;
          isLookingForDone = completed.contains('intentions') || (data['wizardStepCompleted'] ?? 0) >= 4;
          isDealbreakersDone = completed.contains('dealbreakers') || (data['wizardStepCompleted'] ?? 0) >= 5;
          isVerificationDone = completed.contains('verification') || (data['wizardStepCompleted'] ?? 0) >= 6;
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
  }) async {
    if (isWaliActive != null) isWaliSupervisionActive = isWaliActive;
    if (isBlurred != null) isPhotoBlurred = isBlurred;
    if (isIncognito != null) isIncognitoMode = isIncognito;
    if (isDiscoveryVisible != null) showInDiscovery = isDiscoveryVisible;
    notifyListeners();

    try {
      final res = await _userRepository.updatePrivacy({
        'isWaliSupervisionActive': isWaliSupervisionActive,
        'blurredPhotos': isPhotoBlurred,
        'isIncognitoMode': isIncognitoMode,
        'showInDiscovery': showInDiscovery,
      });
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }

  // 1. Basic Info
  Future<bool> completeBasicInfo() async {
    isBasicInfoDone = true;
    notifyListeners();

    try {
      final res = await _userRepository.updateBasicInfo({
        'gender': gender,
        'birthDate': birthDate?.toIso8601String().split('T').first,
        'heightCm': heightCm,
        'education': education,
        'profession': profession,
        'maritalStatus': maritalStatus,
        'location': location,
        'photos': photos,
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
