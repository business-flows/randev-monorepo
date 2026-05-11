import 'dart:async';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../config/api_config.dart';

/// Dio interceptor that adds JWT auth header and handles token refresh
class AuthInterceptor extends Interceptor {
  final Logger _logger = Logger();
  String? _accessToken;
  String? _refreshToken;
  final _refreshController = StreamController<String?>.broadcast();
  bool _isRefreshing = false;
  final List<RequestOptions> _pendingRequests = [];

  // Callbacks for token management (set by AuthService)
  Future<String?> Function()? onTokenExpired;
  Future<void> Function(String accessToken, String refreshToken)? onTokensRefreshed;
  Future<void> Function()? onRefreshFailed;

  void setTokens(String access, String refresh) {
    _accessToken = access;
    _refreshToken = refresh;
  }

  void clearTokens() {
    _accessToken = null;
    _refreshToken = null;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add auth header if token exists
    if (_accessToken != null) {
      options.headers['Authorization'] = 'Bearer $_accessToken';
    }

    // Add content type
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 - token expired
    if (err.response?.statusCode == 401) {
      final originalRequest = err.requestOptions;

      // Avoid infinite loops on refresh endpoint
      if (originalRequest.path.contains('/auth/refresh')) {
        handler.reject(err);
        return;
      }

      if (_isRefreshing) {
        // Queue this request
        _pendingRequests.add(originalRequest);
        return;
      }

      _isRefreshing = true;

      try {
        final newToken = await onTokenExpired?.call();

        if (newToken != null) {
          // Retry original request with new token
          originalRequest.headers['Authorization'] = 'Bearer $newToken';
          final response = await Dio().fetch(originalRequest);
          handler.resolve(response);

          // Retry pending requests
          for (final pending in _pendingRequests) {
            pending.headers['Authorization'] = 'Bearer $newToken';
            try {
              await Dio().fetch(pending);
            } catch (e) {
              _logger.w('Failed to retry pending request: ${pending.path}');
            }
          }
          _pendingRequests.clear();
        } else {
          handler.reject(err);
          onRefreshFailed?.call();
        }
      } catch (e) {
        _logger.e('Token refresh failed: $e');
        handler.reject(err);
        onRefreshFailed?.call();
      } finally {
        _isRefreshing = false;
      }
    } else {
      handler.next(err);
    }
  }

  void dispose() {
    _refreshController.close();
  }
}
