import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/network_caller.dart';

class ReadinessRepository {
  final NetworkCaller _net;

  ReadinessRepository(this._net);

  Future<ApiResponse<Map<String, dynamic>>> getQuestions() =>
      _net.getRequest<Map<String, dynamic>>(endpoint: ApiEndpoints.readinessQuestions);

  Future<ApiResponse<Map<String, dynamic>>> getStatus() =>
      _net.getRequest<Map<String, dynamic>>(endpoint: ApiEndpoints.readinessStatus);

  Future<ApiResponse<Map<String, dynamic>>> submit(List<Map<String, dynamic>> answers) =>
      _net.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.readinessSubmit,
        body: {'answers': answers},
      );

  Future<ApiResponse<Map<String, dynamic>>> saveIntentStatement(String statement) =>
      _net.putRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.readinessIntentStatement,
        body: {'statement': statement},
      );
}
