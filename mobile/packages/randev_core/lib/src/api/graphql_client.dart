import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:logger/logger.dart';
import '../config/api_config.dart';
import '../interceptors/auth_interceptor.dart';
import '../interceptors/logging_interceptor.dart';
import '../interceptors/error_interceptor.dart';
import '../result/result.dart';

/// Typed GraphQL/REST API client built on Dio
class RandevApiClient {
  late final Dio _dio;
  final Logger _logger;
  final AuthInterceptor _authInterceptor;

  Dio get dio => _dio;

  RandevApiClient({
    Logger? logger,
    AuthInterceptor? authInterceptor,
    String? baseUrl,
  })  : _logger = logger ?? Logger(),
        _authInterceptor = authInterceptor ?? AuthInterceptor() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        contentType: 'application/json',
        responseType: ResponseType.json,
      ),
    );

    // Add interceptors
    _dio.interceptors.add(_authInterceptor);
    _dio.interceptors.add(ErrorInterceptor());
    _dio.interceptors.add(LoggingInterceptor(logger: _logger));
    _dio.interceptors.add(
      RetryInterceptor(
        dio: _dio,
        retries: ApiConfig.maxRetries,
        retryDelays: const [
          Duration(seconds: 1),
          Duration(seconds: 2),
          Duration(seconds: 3),
        ],
      ),
    );
  }

  // ─── GraphQL Queries ───────────────────────────────────────────────

  Future<Result<T>> query<T>({
    required String document,
    Map<String, dynamic>? variables,
    required T Function(Map<String, dynamic> data) parser,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.graphqlEndpoint,
        data: {
          'query': document,
          if (variables != null) 'variables': variables,
        },
      );

      final data = response.data;
      if (data == null) {
        return Result.failure(ServerError('Empty response from server'));
      }

      // Handle GraphQL errors
      if (data['errors'] != null) {
        final errors = data['errors'] as List;
        final firstError = errors.first['message'] as String;
        return Result.failure(ServerError(firstError));
      }

      return Result.success(parser(data['data'] as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e, st) {
      return Result.failure(UnknownError(e.toString(), error: e, stackTrace: st));
    }
  }

  Future<Result<T>> mutate<T>({
    required String document,
    Map<String, dynamic>? variables,
    required T Function(Map<String, dynamic> data) parser,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.graphqlEndpoint,
        data: {
          'query': document,
          if (variables != null) 'variables': variables,
        },
      );

      final data = response.data;
      if (data == null) {
        return Result.failure(ServerError('Empty response from server'));
      }

      if (data['errors'] != null) {
        final errors = data['errors'] as List;
        final firstError = errors.first['message'] as String;
        return Result.failure(ServerError(firstError));
      }

      return Result.success(parser(data['data'] as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e, st) {
      return Result.failure(UnknownError(e.toString(), error: e, stackTrace: st));
    }
  }

  // ─── REST Endpoints ────────────────────────────────────────────────

  Future<Result<T>> get<T>({
    required String path,
    Map<String, dynamic>? queryParams,
    Options? options,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParams,
        options: options,
      );
      return Result.success(parser(response.data));
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e, st) {
      return Result.failure(UnknownError(e.toString(), error: e, stackTrace: st));
    }
  }

  Future<Result<T>> post<T>({
    required String path,
    dynamic data,
    Options? options,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.post(path, data: data, options: options);
      return Result.success(parser(response.data));
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e, st) {
      return Result.failure(UnknownError(e.toString(), error: e, stackTrace: st));
    }
  }

  Future<Result<T>> put<T>({
    required String path,
    dynamic data,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.put(path, data: data);
      return Result.success(parser(response.data));
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e, st) {
      return Result.failure(UnknownError(e.toString(), error: e, stackTrace: st));
    }
  }

  Future<Result<T>> patch<T>({
    required String path,
    dynamic data,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.patch(path, data: data);
      return Result.success(parser(response.data));
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e, st) {
      return Result.failure(UnknownError(e.toString(), error: e, stackTrace: st));
    }
  }

  Future<Result<void>> delete<T>({
    required String path,
    dynamic data,
  }) async {
    try {
      await _dio.delete(path, data: data);
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e, st) {
      return Result.failure(UnknownError(e.toString(), error: e, stackTrace: st));
    }
  }

  // ─── File Upload ───────────────────────────────────────────────────

  Future<Result<T>> uploadFile<T>({
    required String path,
    required String filePath,
    required String fieldName,
    Map<String, dynamic>? extraFields,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
        if (extraFields != null) ...extraFields,
      });

      final response = await _dio.post(path, data: formData);
      return Result.success(parser(response.data));
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e, st) {
      return Result.failure(UnknownError(e.toString(), error: e, stackTrace: st));
    }
  }

  // ─── Helpers ───────────────────────────────────────────────────────

  AppError _mapDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    final message = data?['message'] ?? error.message ?? 'Request failed';

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkError('Connection timed out', statusCode: statusCode);
      case DioExceptionType.connectionError:
        return NetworkError('No internet connection', statusCode: statusCode);
      case DioExceptionType.badResponse:
        return _mapHttpError(statusCode, message, data);
      default:
        return UnknownError(message, error: error);
    }
  }

  AppError _mapHttpError(int? code, String message, dynamic data) {
    switch (code) {
      case 400:
        return ValidationError(message);
      case 401:
        return AuthError(message);
      case 403:
        return AuthError('Permission denied');
      case 404:
        return NotFoundError(message);
      case 422:
        final errors = data?['errors'] != null
            ? (data['errors'] as Map<String, dynamic>)
                .map((k, v) => MapEntry(k, (v as List).cast<String>()))
            : null;
        return ValidationError(message, errors: errors);
      case >= 500:
        return ServerError(message, code: code?.toString());
      default:
        return UnknownError(message);
    }
  }

  void dispose() {
    _authInterceptor.dispose();
    _dio.close();
  }
}
