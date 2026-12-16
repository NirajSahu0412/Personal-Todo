import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  /// Converts any error thrown by Dio into a user-friendly [ApiException].
  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] is String) {
        return ApiException(data['message'] as String, error.response?.statusCode);
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return ApiException('Cannot reach the server. Check your connection and try again.');
      }
      return ApiException('Something went wrong. Please try again.', error.response?.statusCode);
    }
    return ApiException('Something went wrong. Please try again.');
  }

  @override
  String toString() => message;
}
