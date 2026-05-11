import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

/// Dio interceptor for request/response logging
class LoggingInterceptor extends Interceptor {
  final Logger _logger;
  final bool logRequestBody;
  final bool logResponseBody;

  LoggingInterceptor({
    Logger? logger,
    this.logRequestBody = true,
    this.logResponseBody = true,
  }) : _logger = logger ?? Logger();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.i('''
==> REQUEST
  METHOD: ${options.method}
  PATH: ${options.path}
  BASE_URL: ${options.baseUrl}
  HEADERS: ${options.headers}
  ${logRequestBody ? 'BODY: ${options.data}' : ''}
''');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.i('''
<== RESPONSE
  STATUS: ${response.statusCode}
  PATH: ${response.requestOptions.path}
  ${logResponseBody ? 'BODY: ${response.data}' : ''}
''');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e('''
<== ERROR
  STATUS: ${err.response?.statusCode}
  PATH: ${err.requestOptions.path}
  MESSAGE: ${err.message}
  ${err.response != null ? 'BODY: ${err.response?.data}' : ''}
''');
    handler.next(err);
  }
}
