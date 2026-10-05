import 'package:dio/dio.dart';

enum NetworkErrorType {
  connectionTimeout,
  sendTimeout,
  receiveTimeout,
  badCertificate,
  badResponse,
  cancel,
  connectionError,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validationError,
  tooManyRequests,
  serverError,
  unknown,
}

class NetworkException implements Exception {
  final String message;
  final int? statusCode;
  final NetworkErrorType type;
  final dynamic data;
  final dynamic errors;

  const NetworkException({
    required this.message,
    this.statusCode,
    this.type = NetworkErrorType.unknown,
    this.data,
    this.errors,
  });

  factory NetworkException.fromDioException(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
        return const NetworkException(
          message: 'Connection timeout. Please check your internet connection.',
          type: NetworkErrorType.connectionTimeout,
        );
      case DioExceptionType.sendTimeout:
        return const NetworkException(
          message: 'Send timeout. Please try again.',
          type: NetworkErrorType.sendTimeout,
        );
      case DioExceptionType.receiveTimeout:
        return const NetworkException(
          message: 'Receive timeout. Server took too long to respond.',
          type: NetworkErrorType.receiveTimeout,
        );
      case DioExceptionType.badCertificate:
        return const NetworkException(
          message: 'Bad SSL Certificate. Connection is not secure.',
          type: NetworkErrorType.badCertificate,
        );
      case DioExceptionType.cancel:
        return const NetworkException(
          message: 'Request was cancelled.',
          type: NetworkErrorType.cancel,
        );
      case DioExceptionType.connectionError:
        return const NetworkException(
          message: 'No internet connection. Please verify your network.',
          type: NetworkErrorType.connectionError,
        );
      case DioExceptionType.badResponse:
        return NetworkException._fromBadResponse(dioException.response);
      case DioExceptionType.unknown:
      default:
        return NetworkException(
          message: dioException.message ?? 'An unknown network error occurred.',
          type: NetworkErrorType.unknown,
        );
    }
  }

  factory NetworkException._fromBadResponse(Response? response) {
    final statusCode = response?.statusCode ?? 500;
    final dynamic responseData = response?.data;
    
    String message = 'Something went wrong';
    dynamic errors;

    if (responseData is Map<String, dynamic>) {
      message = responseData['message']?.toString() ??
          responseData['error']?.toString() ??
          message;
      errors = responseData['errors'] ?? responseData['error'];
    }

    NetworkErrorType type;
    switch (statusCode) {
      case 400:
        type = NetworkErrorType.badResponse;
        break;
      case 401:
        type = NetworkErrorType.unauthorized;
        message = message.isEmpty ? 'Unauthorized. Please login again.' : message;
        break;
      case 403:
        type = NetworkErrorType.forbidden;
        message = message.isEmpty ? 'Forbidden access.' : message;
        break;
      case 404:
        type = NetworkErrorType.notFound;
        message = message.isEmpty ? 'Requested resource not found.' : message;
        break;
      case 409:
        type = NetworkErrorType.conflict;
        break;
      case 422:
        type = NetworkErrorType.validationError;
        break;
      case 429:
        type = NetworkErrorType.tooManyRequests;
        message = 'Too many requests. Please slow down.';
        break;
      case 500:
      case 502:
      case 503:
        type = NetworkErrorType.serverError;
        message = 'Server is currently unavailable. Please try again later.';
        break;
      default:
        type = NetworkErrorType.unknown;
    }

    return NetworkException(
      message: message,
      statusCode: statusCode,
      type: type,
      data: responseData,
      errors: errors,
    );
  }

  @override
  String toString() => 'NetworkException(message: $message, statusCode: $statusCode, type: $type)';
}
