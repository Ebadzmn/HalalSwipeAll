import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../services/storage_service.dart';
import 'api_interceptor.dart';
import 'api_response.dart';
import 'network_exception.dart';

class NetworkCaller {
  late final Dio _dio;
  final StorageService _storageService;

  NetworkCaller({
    Dio? dio,
    StorageService? storageService,
    String? baseUrl,
  }) : _storageService = storageService ?? StorageService() {
    _dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: baseUrl ?? ApiEndpoints.baseUrl,
            connectTimeout: ApiEndpoints.connectTimeout,
            receiveTimeout: ApiEndpoints.receiveTimeout,
            sendTimeout: ApiEndpoints.sendTimeout,
            responseType: ResponseType.json,
          ),
        );

    _dio.interceptors.add(ApiInterceptor(_storageService));
  }

  Dio get rawDio => _dio;

  // GET Request
  Future<ApiResponse<T>> getRequest<T>({
    required String endpoint,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    Options? options,
    T Function(dynamic json)? fromJson,
  }) async {
    return _sendRequest<T>(
      () => _dio.get(
        endpoint,
        queryParameters: queryParams,
        options: _mergeOptions(options, headers),
      ),
      fromJson: fromJson,
    );
  }

  // POST Request
  Future<ApiResponse<T>> postRequest<T>({
    required String endpoint,
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    Options? options,
    T Function(dynamic json)? fromJson,
  }) async {
    return _sendRequest<T>(
      () => _dio.post(
        endpoint,
        data: body,
        queryParameters: queryParams,
        options: _mergeOptions(options, headers),
      ),
      fromJson: fromJson,
    );
  }

  // PUT Request
  Future<ApiResponse<T>> putRequest<T>({
    required String endpoint,
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    Options? options,
    T Function(dynamic json)? fromJson,
  }) async {
    return _sendRequest<T>(
      () => _dio.put(
        endpoint,
        data: body,
        queryParameters: queryParams,
        options: _mergeOptions(options, headers),
      ),
      fromJson: fromJson,
    );
  }

  // PATCH Request
  Future<ApiResponse<T>> patchRequest<T>({
    required String endpoint,
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    Options? options,
    T Function(dynamic json)? fromJson,
  }) async {
    return _sendRequest<T>(
      () => _dio.patch(
        endpoint,
        data: body,
        queryParameters: queryParams,
        options: _mergeOptions(options, headers),
      ),
      fromJson: fromJson,
    );
  }

  // DELETE Request
  Future<ApiResponse<T>> deleteRequest<T>({
    required String endpoint,
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    Options? options,
    T Function(dynamic json)? fromJson,
  }) async {
    return _sendRequest<T>(
      () => _dio.delete(
        endpoint,
        data: body,
        queryParameters: queryParams,
        options: _mergeOptions(options, headers),
      ),
      fromJson: fromJson,
    );
  }

  // Common Request Executor
  Future<ApiResponse<T>> _sendRequest<T>(
    Future<Response> Function() requestCall, {
    T Function(dynamic json)? fromJson,
  }) async {
    try {
      final Response response = await requestCall();
      final statusCode = response.statusCode ?? 200;

      if (response.data is Map<String, dynamic>) {
        return ApiResponse<T>.fromMap(
          response.data as Map<String, dynamic>,
          statusCode: statusCode,
          fromJson: fromJson,
        );
      } else {
        return ApiResponse<T>(
          success: statusCode >= 200 && statusCode < 300,
          statusCode: statusCode,
          data: response.data as T?,
        );
      }
    } on DioException catch (dioErr) {
      final networkEx = NetworkException.fromDioException(dioErr);
      return ApiResponse<T>.error(
        statusCode: networkEx.statusCode ?? 500,
        message: networkEx.message,
        errors: networkEx.errors ?? networkEx.data,
      );
    } catch (e) {
      return ApiResponse<T>.error(
        statusCode: 500,
        message: 'Unexpected error: ${e.toString()}',
      );
    }
  }

  Options _mergeOptions(Options? options, Map<String, String>? headers) {
    final opt = options ?? Options();
    if (headers != null) {
      opt.headers = {...?opt.headers, ...headers};
    }
    return opt;
  }
}
