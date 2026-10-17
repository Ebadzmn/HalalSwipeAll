import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/network_caller.dart';

class UserRepository {
  final NetworkCaller _networkCaller;

  UserRepository([NetworkCaller? networkCaller])
      : _networkCaller = networkCaller ?? NetworkCaller();

  // 1. GET: Fetch My Profile
  Future<ApiResponse<Map<String, dynamic>>> getProfile() async {
    return await _networkCaller.getRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.profile,
    );
  }

  // 2. GET: Fetch Any User Profile by ID
  Future<ApiResponse<Map<String, dynamic>>> getProfileById(String idOrUserId) async {
    return await _networkCaller.getRequest<Map<String, dynamic>>(
      endpoint: '${ApiEndpoints.profile}/$idOrUserId',
    );
  }

  // 2. POST Example: Register User
  Future<ApiResponse<Map<String, dynamic>>> register({
    required String fullName,
    required String email,
    required String password,
    String? gender,
  }) async {
    return await _networkCaller.postRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.register,
      body: {
        'fullName': fullName,
        'email': email,
        'password': password,
        if (gender != null) 'gender': gender,
      },
    );
  }

  // 3. POST Example: Login User
  Future<ApiResponse<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    return await _networkCaller.postRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.login,
      body: {
        'email': email,
        'password': password,
      },
    );
  }

  // 4. PATCH Example: Update Profile Basic Info
  Future<ApiResponse<Map<String, dynamic>>> updateBasicInfo(
    Map<String, dynamic> basicInfoData,
  ) async {
    return await _networkCaller.patchRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.basicInfo,
      body: basicInfoData,
    );
  }

  // 5. PATCH Example: Update Lifestyle & Values
  Future<ApiResponse<Map<String, dynamic>>> updateLifestyle(
    Map<String, dynamic> lifestyleData,
  ) async {
    return await _networkCaller.patchRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.lifestyle,
      body: lifestyleData,
    );
  }

  // 6. PATCH: Update Deen & Practice
  Future<ApiResponse<Map<String, dynamic>>> updateDeen(
    Map<String, dynamic> deenData,
  ) async {
    return await _networkCaller.patchRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.deen,
      body: deenData,
    );
  }

  // 7. PATCH: Update Intentions & Looking For
  Future<ApiResponse<Map<String, dynamic>>> updateIntentions(
    Map<String, dynamic> intentionsData,
  ) async {
    return await _networkCaller.patchRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.intentions,
      body: intentionsData,
    );
  }

  // 8. PATCH: Update Dealbreakers
  Future<ApiResponse<Map<String, dynamic>>> updateDealbreakers(
    Map<String, dynamic> dealbreakersData,
  ) async {
    return await _networkCaller.patchRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.dealbreakers,
      body: dealbreakersData,
    );
  }

  // 9. POST: Verification & Wali
  Future<ApiResponse<Map<String, dynamic>>> verifyProfile(
    Map<String, dynamic> verifyData,
  ) async {
    return await _networkCaller.postRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.verifyProfile,
      body: verifyData,
    );
  }

  // 9b. Upload Media Base64
  Future<ApiResponse<Map<String, dynamic>>> uploadMedia({
    required String base64Data,
    String extension = 'jpg',
  }) async {
    return await _networkCaller.postRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.uploadMedia,
      body: {
        'base64Data': base64Data,
        'extension': extension,
      },
    );
  }

  // 9c. POST: Submit NID & Live Selfie for Verification
  Future<ApiResponse<Map<String, dynamic>>> submitVerification(
    Map<String, dynamic> data,
  ) async {
    return await _networkCaller.postRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.submitVerification,
      body: data,
    );
  }

  // 9d. GET: Check Verification Status
  Future<ApiResponse<Map<String, dynamic>>> getVerificationStatus() async {
    return await _networkCaller.getRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.verificationStatus,
    );
  }

  // 10. PATCH: Privacy & Halal Supervision Settings
  Future<ApiResponse<Map<String, dynamic>>> updatePrivacy(
    Map<String, dynamic> privacyData,
  ) async {
    return await _networkCaller.patchRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.privacy,
      body: privacyData,
    );
  }

  // 11. POST: Complete Setup
  Future<ApiResponse<Map<String, dynamic>>> completeSetup() async {
    return await _networkCaller.postRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.completeSetup,
    );
  }

  // 11. PUT: Full Profile / Wizard Update
  Future<ApiResponse<Map<String, dynamic>>> updateProfileFull(
    Map<String, dynamic> fullProfileData,
  ) async {
    return await _networkCaller.putRequest<Map<String, dynamic>>(
      endpoint: '${ApiEndpoints.profile}/wizard',
      body: fullProfileData,
    );
  }

  // 12. DELETE: Logout / Account Deletion
  Future<ApiResponse<void>> logout() async {
    return await _networkCaller.postRequest<void>(
      endpoint: ApiEndpoints.logout,
    );
  }
}
