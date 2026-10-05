class ApiResponse<T> {
  final bool success;
  final int statusCode;
  final T? data;
  final String? message;
  final dynamic errors;

  const ApiResponse({
    required this.success,
    required this.statusCode,
    this.data,
    this.message,
    this.errors,
  });

  bool get isSuccess => success && statusCode >= 200 && statusCode < 300;

  factory ApiResponse.fromMap(
    Map<String, dynamic> map, {
    required int statusCode,
    T Function(dynamic json)? fromJson,
  }) {
    final bool isSuccess = map['success'] == true || (statusCode >= 200 && statusCode < 300);
    final rawData = map['data'];
    
    return ApiResponse<T>(
      success: isSuccess,
      statusCode: statusCode,
      data: (fromJson != null && rawData != null) ? fromJson(rawData) : rawData as T?,
      message: map['message'] as String?,
      errors: map['errors'] ?? map['error'],
    );
  }

  factory ApiResponse.error({
    required int statusCode,
    String? message,
    dynamic errors,
  }) {
    return ApiResponse<T>(
      success: false,
      statusCode: statusCode,
      message: message ?? 'An unexpected error occurred',
      errors: errors,
    );
  }

  @override
  String toString() {
    return 'ApiResponse(success: $success, statusCode: $statusCode, message: $message, data: $data, errors: $errors)';
  }
}
