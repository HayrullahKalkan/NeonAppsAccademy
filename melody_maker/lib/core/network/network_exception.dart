import 'package:dio/dio.dart';

class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  const NetworkException({required this.message, this.statusCode});

  factory NetworkException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return const NetworkException(message: 'Connection timed out.');

      case DioExceptionType.sendTimeout:
        return const NetworkException(message: 'Request timed out.');

      case DioExceptionType.receiveTimeout:
        return const NetworkException(message: 'Server response timed out.');

      case DioExceptionType.connectionError:
        return const NetworkException(
          message: 'Unable to connect to the server.',
        );

      case DioExceptionType.badCertificate:
        return const NetworkException(message: 'Security certificate error.');

      case DioExceptionType.cancel:
        return const NetworkException(message: 'Request cancelled.');

      case DioExceptionType.badResponse:
        return NetworkException(
          message: _getStatusMessage(error.response?.statusCode),
          statusCode: error.response?.statusCode,
        );

      default:
        return const NetworkException(message: 'An unexpected error occurred.');
    }
  }

  static String _getStatusMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request.';
      case 401:
        return 'Authentication required.';
      case 403:
        return 'Access denied.';
      case 404:
        return 'Resource not found.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
        return 'Internal server error.';
      case 502:
        return 'Bad gateway.';
      case 503:
        return 'Service temporarily unavailable.';
      case 504:
        return 'Gateway timeout.';
      default:
        return 'Something went wrong.';
    }
  }

  @override
  String toString() => message;
}
