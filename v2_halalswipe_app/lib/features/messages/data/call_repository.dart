import 'dart:developer' as developer;
import '../../../core/network/network_caller.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';

class CallTokenResponse {
  final String appId;
  final String channelName;
  final String token;
  final int uid;

  CallTokenResponse({
    required this.appId,
    required this.channelName,
    required this.token,
    required this.uid,
  });

  factory CallTokenResponse.fromJson(Map<String, dynamic> json) {
    return CallTokenResponse(
      appId: json['appId'] ?? '',
      channelName: json['channelName'] ?? '',
      token: json['token'] ?? '',
      uid: json['uid'] is int ? json['uid'] : 0,
    );
  }
}

class CallRepository {
  final NetworkCaller _networkCaller = NetworkCaller();

  /// Fetch Agora RTC Token from backend
  Future<CallTokenResponse?> getCallToken({
    required String channelName,
    String role = 'publisher',
  }) async {
    try {
      final ApiResponse response = await _networkCaller.getRequest(
        endpoint: ApiEndpoints.callsToken,
        queryParams: {
          'channelName': channelName,
          'role': role,
        },
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data['data'] ?? response.data;
        return CallTokenResponse.fromJson(data);
      }
      return null;
    } catch (e) {
      developer.log('❌ [CallRepository] Failed to get call token: $e');
      return null;
    }
  }
}
