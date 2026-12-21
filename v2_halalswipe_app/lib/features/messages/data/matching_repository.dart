import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/network_caller.dart';

class MatchingRepository {
  final NetworkCaller _networkCaller;

  MatchingRepository([NetworkCaller? networkCaller])
      : _networkCaller = networkCaller ?? NetworkCaller();

  // 1. Get Matches & Conversations
  Future<ApiResponse<Map<String, dynamic>>> getMatchesAndConversations() async {
    return await _networkCaller.getRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.matches,
    );
  }

  // 2. Get Potential Matches Feed with Advanced Location & Demographic Filtering
  Future<ApiResponse<Map<String, dynamic>>> getFeed({
    int page = 1,
    int limit = 20,
    double? latitude,
    double? longitude,
    double? maxDistanceMiles,
    String? city,
    String? country,
    bool? includeRelocation,
    int? ageMin,
    int? ageMax,
    String? educationLevel,
    String? profession,
    String? practicingLevel,
  }) async {
    final Map<String, dynamic> queryParams = {
      'page': page,
      'limit': limit,
    };

    if (latitude != null && !latitude.isNaN) queryParams['latitude'] = latitude;
    if (longitude != null && !longitude.isNaN) queryParams['longitude'] = longitude;
    if (maxDistanceMiles != null && maxDistanceMiles > 0) {
      queryParams['maxDistanceMiles'] = maxDistanceMiles;
    }
    if (city != null && city.trim().isNotEmpty && city.toLowerCase() != 'any') {
      queryParams['city'] = city.trim();
    }
    if (country != null && country.trim().isNotEmpty && country.toLowerCase() != 'any') {
      queryParams['country'] = country.trim();
    }
    if (includeRelocation != null) queryParams['includeRelocation'] = includeRelocation;
    if (ageMin != null && ageMin > 0) queryParams['ageMin'] = ageMin;
    if (ageMax != null && ageMax > 0) queryParams['ageMax'] = ageMax;
    if (educationLevel != null && educationLevel != 'Any' && educationLevel.isNotEmpty) {
      queryParams['educationLevel'] = educationLevel;
    }
    if (profession != null && profession != 'Any' && profession.isNotEmpty) {
      queryParams['profession'] = profession;
    }
    if (practicingLevel != null && practicingLevel != 'Any' && practicingLevel.isNotEmpty) {
      queryParams['practicingLevel'] = practicingLevel;
    }

    return await _networkCaller.getRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.feed,
      queryParams: queryParams,
    );
  }

  // Daily curated matches (3-5 per local day, dealbreakers already enforced)
  Future<ApiResponse<Map<String, dynamic>>> getDailyMatches() async {
    return await _networkCaller.getRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.dailyMatches,
      queryParams: {'tzOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes},
    );
  }

  // "Why this score" + conversation starters for one profile
  Future<ApiResponse<Map<String, dynamic>>> getMatchInsights(String targetUserId) async {
    return await _networkCaller.getRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.matchInsights(targetUserId),
    );
  }

  // 3. Get Received Likes (Who Liked Me)
  Future<ApiResponse<Map<String, dynamic>>> getLikesReceived() async {
    return await _networkCaller.getRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.likesReceived,
    );
  }

  // 4. Perform Swipe (LIKE / PASS / SUPERLIKE)
  Future<ApiResponse<Map<String, dynamic>>> swipe({
    required String targetUserId,
    required String action, // 'LIKE' | 'PASS' | 'SUPERLIKE'
  }) async {
    return await _networkCaller.postRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.swipe,
      body: {
        'targetUserId': targetUserId,
        'action': action,
      },
    );
  }

  // 5. Unmatch
  Future<ApiResponse<Map<String, dynamic>>> unmatch({
    required String matchId,
    String? reason,
  }) async {
    return await _networkCaller.postRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.unmatch,
      body: {
        'matchId': matchId,
        if (reason != null) 'reason': reason,
      },
    );
  }
}
