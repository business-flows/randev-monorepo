/// Randev Core Package - Shared infrastructure for all Randev apps
///
/// Exports:
/// - Result<T> type for error handling
/// - RandevApiClient for GraphQL/REST API calls
/// - AuthService for authentication
/// - StorageService for local cache
/// - NotificationService for push notifications
/// - ConnectivityService for network status
/// - API configuration and interceptors
library randev_core;

// Result
export 'src/result/result.dart';

// API Client
export 'src/api/graphql_client.dart';

// Auth
export 'src/auth/auth_service.dart';

// Storage
export 'src/storage/storage_service.dart';

// Notifications
export 'src/notifications/notification_service.dart';

// Connectivity
export 'src/connectivity/connectivity_service.dart';

// Config
export 'src/config/api_config.dart';

// Interceptors
export 'src/interceptors/auth_interceptor.dart';
export 'src/interceptors/logging_interceptor.dart';
export 'src/interceptors/error_interceptor.dart';
