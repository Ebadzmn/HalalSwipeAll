import 'package:flutter/material.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/services/storage_service.dart';
import '../../../routes/app_routes.dart';
import '../../messages/data/matching_repository.dart';
import '../../profile_setup/controller/profile_setup_controller.dart';

class CompatibilityReason {
  final String label;
  final double points;
  final double max;
  final String status; // strong | partial | low
  final String note;

  const CompatibilityReason({
    required this.label,
    required this.points,
    required this.max,
    required this.status,
    required this.note,
  });

  factory CompatibilityReason.fromJson(Map<String, dynamic> json) => CompatibilityReason(
        label: json['label']?.toString() ?? '',
        points: (json['points'] as num?)?.toDouble() ?? 0,
        max: (json['max'] as num?)?.toDouble() ?? 0,
        status: json['status']?.toString() ?? 'partial',
        note: json['note']?.toString() ?? '',
      );
}

class MatchProfile {
  final String id;
  final String userId;
  final String gender;
  final String name;
  final int age;
  final String city;
  final String state;
  final String profession;
  final String education;
  final int matchPercentage;
  final String imageUrl;
  final String bio;
  final String prayerHabit;
  final String modesty;
  final String marriageTimeline;
  final String livingPreference;
  final List<String> interests;
  final bool isVerified;
  final bool isWaliInvolved;
  final bool isPhotoBlurred;
  final String height;
  final String ethnicity;
  final String diet;
  final String quranHabit;
  final String relocation;
  final String speaks;
  final String distanceText;
  final double? distanceMiles;
  final List<Map<String, String>> icebreakers;
  final List<String> dealbreakers;
  final List<CompatibilityReason> compatibilityReasons;
  final List<String> conversationStarters;
  final bool verifiedIntent;
  final String? activityLabel;
  final String? readinessLevel;

  const MatchProfile({
    required this.id,
    required this.userId,
    this.gender = '',
    required this.name,
    required this.age,
    required this.city,
    required this.state,
    required this.profession,
    required this.education,
    required this.matchPercentage,
    required this.imageUrl,
    required this.bio,
    required this.prayerHabit,
    required this.modesty,
    required this.marriageTimeline,
    required this.livingPreference,
    required this.interests,
    this.isVerified = true,
    this.isWaliInvolved = true,
    this.isPhotoBlurred = false,
    this.height = '5\'7" (170 cm)',
    this.ethnicity = 'South Asian / Arab / Somali',
    this.diet = 'Strictly Halal & Zabiha Only',
    this.quranHabit = 'Daily Reader & Tafseer Enthusiast',
    this.relocation = 'Open to Relocate within Country',
    this.speaks = 'English, Arabic (Conversational)',
    this.distanceText = '',
    this.distanceMiles,
    this.icebreakers = const [
      {
        'prompt': '🕌 My idea of an ideal weekend...',
        'answer': 'Attending a weekend Islamic lecture or Halaqa, discovering cozy halal cafes, and spending quality time cooking with family.'
      },
      {
        'prompt': '✨ A quality I value most in a partner...',
        'answer': 'Deep-rooted Taqwa, emotional intelligence, kindness towards parents, and striving to build a peaceful, barakah-filled home.'
      },
      {
        'prompt': '📖 Favorite Quran Verse / Reflection...',
        'answer': '“And He created for you mates from yourselves that you may find tranquility in them; and He placed between you affection and mercy.” — Surah Ar-Rum (30:21)'
      }
    ],
    this.dealbreakers = const [
      'Irregular Salah (Must be punctual with 5 daily prayers)',
      'Smoking / Vaping / Shisha',
      'Disrespectful communication or lack of family involvement',
    ],
    this.compatibilityReasons = const [],
    this.conversationStarters = const [],
    this.verifiedIntent = false,
    this.activityLabel,
    this.readinessLevel,
  });

  factory MatchProfile.fromJson(Map<String, dynamic> json) {
    final userObj = json['userId'];
    String uId = '';
    bool verified = false;

    if (userObj is Map<String, dynamic>) {
      uId = userObj['_id']?.toString() ?? userObj['id']?.toString() ?? '';
      verified = userObj['isVerified'] == true;
    } else if (userObj is String) {
      uId = userObj;
    } else {
      uId = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    }

    // Use backend-computed age if provided, otherwise calculate from dateOfBirth
    int calculatedAge = (json['age'] is num) ? (json['age'] as num).toInt() : 0;
    if (calculatedAge <= 0 && json['dateOfBirth'] != null) {
      try {
        final dob = DateTime.parse(json['dateOfBirth'].toString());
        final now = DateTime.now();
        calculatedAge = now.year - dob.year;
        if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
          calculatedAge--;
        }
      } catch (_) {}
    }

    String cleanLocPart(dynamic val) {
      final s = val?.toString().trim() ?? '';
      return (s.isEmpty || s.toLowerCase() == 'not set') ? '' : s;
    }

    String parsedCity = cleanLocPart(json['city']);
    String parsedState = cleanLocPart(json['country']);
    final String rawLocation = cleanLocPart(json['location']);
    if (parsedCity.isEmpty && rawLocation.isNotEmpty) {
      final parts = rawLocation.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      if (parts.isNotEmpty) parsedCity = parts.first;
      if (parsedState.isEmpty && parts.length > 1) {
        parsedState = parts.sublist(1).join(', ');
      }
    }

    bool isRemotePhotoUrl(String val) {
      final t = val.trim();
      return t.startsWith('http://') || t.startsWith('https://') || t.startsWith('/uploads/');
    }

    final List photosList = json['photos'] is List ? json['photos'] : [];
    final List<String> validRemotePhotos = photosList
        .map((e) => e?.toString().trim() ?? '')
        .where(isRemotePhotoUrl)
        .toList();
    final String selfieFallback = json['liveSelfieImage']?.toString().trim() ?? '';
    final String rawGender = json['gender']?.toString().toUpperCase() ?? '';
    final String normalizedGender =
        (rawGender == 'MALE' || rawGender == 'BROTHER')
            ? 'MALE'
            : (rawGender == 'FEMALE' || rawGender == 'SISTER')
                ? 'FEMALE'
                : '';
    final String g = normalizedGender.isNotEmpty ? normalizedGender : 'FEMALE';
    final String defaultAvatar = (g == 'MALE')
        ? 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=800&auto=format&fit=crop'
        : 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=800&auto=format&fit=crop';
    final String photo = validRemotePhotos.isNotEmpty
        ? validRemotePhotos.first
        : (isRemotePhotoUrl(selfieFallback)
            ? selfieFallback
            : (photosList.isNotEmpty && photosList.first.toString().trim().isNotEmpty)
                ? photosList.first.toString()
                : defaultAvatar);

    final List<String> interestsList = json['interests'] is List
        ? (json['interests'] as List).map((e) => e.toString()).toList()
        : ['🕌 Deen', '📚 Reading', '☕ Coffee'];

    final List<String> dealbreakerList = json['dealbreakers'] is List
        ? (json['dealbreakers'] as List).map((e) => e.toString()).toList()
        : ['Irregular Salah', 'Smoking/Alcohol'];

    final List<String> languagesList = json['languages'] is List
        ? (json['languages'] as List).map((e) => e.toString()).toList()
        : ['English'];

    return MatchProfile(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      userId: uId,
      gender: normalizedGender,
      name: json['fullName']?.toString() ?? (g == 'MALE' ? 'Muslim Brother' : 'Muslim Sister'),
      age: calculatedAge > 0 ? calculatedAge : 24,
      city: parsedCity,
      state: parsedState,
      profession: json['profession']?.toString() ?? 'Professional',
      education: json['educationLevel']?.toString() ?? 'University Graduate',
      matchPercentage: (json['compatibilityScore'] is num)
          ? (json['compatibilityScore'] as num).toInt()
          : 88,
      imageUrl: photo,
      bio: json['bio']?.toString() ?? 'Practicing Muslim looking for a righteous spouse on the Sunnah.',
      prayerHabit: json['prayerFrequency']?.toString() ?? json['practicingLevel']?.toString() ?? 'Always (5 Times Daily)',
      modesty: json['modestyPractice']?.toString() ?? 'Modest Attire',
      marriageTimeline: json['marriageTimeline']?.toString() ?? 'Within 1 Year',
      livingPreference: json['livingArrangement']?.toString() ?? 'Flexible',
      interests: interestsList,
      isVerified: verified || json['isSelfieVerified'] == true,
      isWaliInvolved: json['waliInvolvement'] != null || json['waliName'] != null,
      isPhotoBlurred: json['blurredPhotos'] == true || json['isPhotoBlurred'] == true,
      height: json['heightCm'] != null ? '${json['heightCm']} cm' : '5\'7" (170 cm)',
      ethnicity: json['sect']?.toString() ?? 'Sunni',
      diet: json['dietPreference']?.toString() ?? (json['eatsHalalStrictly'] == true ? 'Strictly Halal' : 'Halal Preferred'),
      quranHabit: json['quranHabit']?.toString() ?? 'Daily Reciter',
      relocation: json['relocationWillingness']?.toString() ?? 'Open to discuss',
      speaks: languagesList.join(', '),
      distanceText: json['distanceText']?.toString() ?? '',
      distanceMiles: json['distanceMiles'] != null ? (json['distanceMiles'] as num).toDouble() : null,
      dealbreakers: dealbreakerList,
      compatibilityReasons: json['compatibilityReasons'] is List
          ? (json['compatibilityReasons'] as List)
              .whereType<Map>()
              .map((e) => CompatibilityReason.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      conversationStarters: json['conversationStarters'] is List
          ? (json['conversationStarters'] as List).map((e) => e.toString()).toList()
          : const [],
      verifiedIntent: json['verifiedIntent'] == true,
      activityLabel: json['activityLabel']?.toString(),
      readinessLevel: json['readinessLevel']?.toString(),
    );
  }
}

class HomeController extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final MatchingRepository _matchingRepo = MatchingRepository(ServiceLocator.networkCaller);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _selectedHeaderTab = 0; // 0 = 'For You', 1 = 'Nearby'
  int get selectedHeaderTab => _selectedHeaderTab;

  int _currentNavIndex = 0; // 0 = Matches, 1 = Messages, 2 = Azura, 3 = Profile, 4 = Ummah
  int get currentNavIndex => _currentNavIndex;

  List<MatchProfile> _profiles = [];
  List<MatchProfile> get profiles => _profiles;

  List<MatchProfile> get curatedMatches => _profiles;

  // Today's curated picks (3-5/day from the backend)
  List<MatchProfile> _dailyMatches = [];
  List<MatchProfile> get dailyMatches => _dailyMatches;
  bool _isDailyLoading = false;
  bool get isDailyLoading => _isDailyLoading;

  Future<void> loadDaily() async {
    _isDailyLoading = true;
    notifyListeners();
    try {
      final res = await _matchingRepo.getDailyMatches();
      if (res.isSuccess && res.data != null) {
        final data = res.data!['data'] ?? res.data!;
        final List list = data['matches'] ?? [];
        _dailyMatches = list
            .map((item) => MatchProfile.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      } else {
        _dailyMatches = [];
      }
    } catch (_) {
      _dailyMatches = [];
    } finally {
      _isDailyLoading = false;
      notifyListeners();
    }
  }

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  MatchProfile? get currentProfile =>
      _profiles.isNotEmpty && _currentIndex < _profiles.length ? _profiles[_currentIndex] : null;

  // Active Filters State
  RangeValues _activeAgeRange = const RangeValues(18, 45);
  double _activeDistanceMiles = 50;
  String _activeCity = '';
  String _activeEducation = 'Any';
  String _activeProfession = 'Any';
  bool _activeIncludeRelocation = true;

  RangeValues get activeAgeRange => _activeAgeRange;
  double get activeDistanceMiles => _activeDistanceMiles;
  String get activeCity => _activeCity;
  String get activeEducation => _activeEducation;
  String get activeProfession => _activeProfession;
  bool get activeIncludeRelocation => _activeIncludeRelocation;

  void setHeaderTab(int index) {
    if (_selectedHeaderTab == index) return;
    _selectedHeaderTab = index;
    notifyListeners();

    if (index == 1) {
      // Nearby tab clicked -> prioritize tighter distance radius (e.g. 25 miles)
      loadFeed(maxDistanceMiles: 25);
    } else {
      loadFeed();
    }
  }

  void setNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }

  Future<void> loadFeed({
    String? city,
    String? practicingLevel,
    double? maxDistanceMiles,
    int? ageMin,
    int? ageMax,
    String? educationLevel,
    String? profession,
    bool? includeRelocation,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await ProfileSetupController().ensureProfileLoaded();

      final res = await _matchingRepo.getFeed(
        page: 1,
        limit: 20,
        city: city ?? (_activeCity.isNotEmpty ? _activeCity : null),
        practicingLevel: practicingLevel,
        maxDistanceMiles: maxDistanceMiles ?? _activeDistanceMiles,
        ageMin: ageMin ?? _activeAgeRange.start.round(),
        ageMax: ageMax ?? _activeAgeRange.end.round(),
        educationLevel: educationLevel ?? (_activeEducation != 'Any' ? _activeEducation : null),
        profession: profession ?? (_activeProfession != 'Any' ? _activeProfession : null),
        includeRelocation: includeRelocation ?? _activeIncludeRelocation,
      );

      if (res.isSuccess && res.data != null) {
        final data = res.data!['data'] ?? res.data!;
        final List feedList = data['feed'] ?? [];

        final setupGender = ProfileSetupController().gender.toUpperCase();
        final isCurrentUserMale = setupGender == 'BROTHER' || setupGender == 'MALE';
        final expectedOppositeGender = isCurrentUserMale ? 'FEMALE' : 'MALE';

        _profiles = feedList
            .map((item) => MatchProfile.fromJson(Map<String, dynamic>.from(item)))
            .where((p) => p.gender.isEmpty || p.gender == expectedOppositeGender)
            .toList();
        _currentIndex = 0;
      } else {
        _profiles = [];
        _currentIndex = 0;
      }
    } catch (_) {
      _profiles = [];
      _currentIndex = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void applyFilters({
    required RangeValues ageRange,
    required double distanceMiles,
    required String city,
    required String education,
    required String profession,
    required bool includeRelocation,
  }) {
    _activeAgeRange = ageRange;
    _activeDistanceMiles = distanceMiles;
    _activeCity = city;
    _activeEducation = education;
    _activeProfession = profession;
    _activeIncludeRelocation = includeRelocation;

    loadFeed(
      ageMin: ageRange.start.round(),
      ageMax: ageRange.end.round(),
      maxDistanceMiles: distanceMiles,
      city: city,
      educationLevel: education,
      profession: profession,
      includeRelocation: includeRelocation,
    );
  }

  Future<bool> swipeRight() async {
    if (_currentIndex < _profiles.length) {
      final profile = _profiles[_currentIndex];
      _currentIndex++;
      notifyListeners();

      final setupGender = ProfileSetupController().gender.toUpperCase();
      final myGender = (setupGender == 'BROTHER' || setupGender == 'MALE') ? 'MALE' : 'FEMALE';
      if (profile.gender.isNotEmpty && profile.gender == myGender) {
        return false;
      }

      try {
        final res = await _matchingRepo.swipe(
          targetUserId: profile.userId.isNotEmpty ? profile.userId : profile.id,
          action: 'LIKE',
        );
        if (res.isSuccess && res.data != null) {
          final data = res.data!['data'] ?? res.data!;
          return data['isMatch'] == true;
        }
      } catch (_) {}
    }
    return false;
  }

  Future<void> swipeLeft() async {
    if (_currentIndex < _profiles.length) {
      final profile = _profiles[_currentIndex];
      _currentIndex++;
      notifyListeners();

      try {
        await _matchingRepo.swipe(
          targetUserId: profile.userId.isNotEmpty ? profile.userId : profile.id,
          action: 'PASS',
        );
      } catch (_) {}
    }
  }

  void resetFeed() {
    loadFeed();
  }

  Future<void> logout(BuildContext context) async {
    await _storageService.clearSession();
    ProfileSetupController().reset();
    if (context.mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    }
  }
}
