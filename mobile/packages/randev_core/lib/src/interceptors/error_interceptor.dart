import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../result/result.dart';

/// Dio interceptor that transforms errors into typed [AppError] instances
class ErrorInterceptor extends Interceptor {
  final Logger _logger = Logger();

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final appError = _mapDioErrorToAppError(err);
    _logger.e('API Error: ${appError.message} (${appError.runtimeType})');
    handler.reject(err);
  }

  AppError _mapDioErrorToAppError(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkError(
          'Connection timed out. Please try again.',
          statusCode: statusCode,
        );

      case DioExceptionType.connectionError:
        return NetworkError(
          'No internet connection. Please check your network.',
          statusCode: statusCode,
        );

      case DioExceptionType.badCertificate:
        return NetworkError(
          'Secure connection failed. Please try again.',
          statusCode: statusCode,
        );

      case DioExceptionType.badResponse:
        return _mapHttpError(statusCode, data);

      case DioExceptionType.cancel:
        return NetworkError('Request was cancelled.');

      case DioExceptionType.unknown:
        return UnknownError(
          'An unexpected error occurred.',
          error: error.error,
        );
    }
  }

  AppError _mapHttpError(int? statusCode, dynamic data) {
    final message = data?['message'] ?? _defaultMessageForStatus(statusCode);
    final errors = data?['errors'] != null
        ? (data['errors'] as Map<String, dynamic>).map(
            (k, v) => MapEntry(k, (v as List).cast<String>()),
          )
        : null;

    switch (statusCode) {
      case 400:
        return ValidationError(message, errors: errors);
      case 401:
        return AuthError('Authentication required. Please log in again.');
      case 403:
        return AuthError('You do not have permission to perform this action.');
      case 404:
        return NotFoundError(message);
      case 409:
        return ValidationError(message, errors: errors);
      case 422:
        return ValidationError(message, errors: errors);
      case >= 500:
        return ServerError(message, code: statusCode?.toString());
      default:
        return UnknownError(message);
    }
  }

  String _defaultMessageForStatus(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request';
      case 401:
        return 'Unauthorized';
      case 403:
        return 'Forbidden';
      case 404:
        return 'Not found';
      case 500:
        return 'Internal server error';
      case 502:
        return 'Bad gateway';
      case 503:
        return 'Service unavailable';
      default:
        return 'An error occurred';
    }
  }
}
