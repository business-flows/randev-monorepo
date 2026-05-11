/// API Configuration for Randev platform
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.randev.app/v1',
  );

  static const String graphqlEndpoint = '/graphql';
  static const String restEndpoint = '/api';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // Retry
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 1);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Cache
  static const Duration cacheMaxAge = Duration(minutes: 5);
  static const Duration defaultCacheDuration = Duration(minutes: 10);

  // Deep Links
  static const String appScheme = 'randev';
  static const String storeDeepLink = '$appScheme://store';
  static const String bookingDeepLink = '$appScheme://booking';

  ApiConfig._();
}
