import 'dart:async';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:logger/logger.dart';
import '../api/graphql_client.dart';
import '../storage/storage_service.dart';
import 'auth_state.dart';

/// Authentication service managing JWT tokens, login state, and session lifecycle
class AuthService extends GetxService {
  final RandevApiClient _apiClient;
  final StorageService _storage;
  final Logger _logger = Logger();

  final Rx<AuthState> authState = AuthState.unauthenticated.obs;
  final Rx<UserProfile?> currentUser = Rx<UserProfile?>(null);

  // Token subject for reactive streams
  final _tokenSubject = StreamController<String?>.broadcast();
  Stream<String?> get tokenStream => _tokenSubject.stream;

  String? get accessToken => _storage.accessToken;
  bool get isAuthenticated => authState.value.isAuthenticated;
  bool get isTokenValid {
    final token = _storage.accessToken;
    if (token == null) return false;
    try {
      return !JwtDecoder.isExpired(token);
    } catch (_) {
      return false;
    }
  }

  AuthService({
    RandevApiClient? apiClient,
    StorageService? storage,
  })  : _apiClient = apiClient ?? Get.find<RandevApiClient>(),
        _storage = storage ?? Get.find<StorageService>();

  @override
  void onInit() {
    super.onInit();
    _initializeAuth();
  }

  /// Initialize auth state from stored tokens
  void _initializeAuth() {
    final token = _storage.accessToken;
    final userData = _storage.userData;

    if (token != null && !JwtDecoder.isExpired(token)) {
      _apiClient.dio.options.headers['Authorization'] = 'Bearer $token';
      if (userData != null) {
        currentUser.value = UserProfile.fromJson(userData);
      }
      authState.value = AuthState.authenticated;
      _tokenSubject.add(token);
    } else {
      authState.value = AuthState.unauthenticated;
    }
  }

  /// Login with email/password
  Future<bool> loginWithEmail(String email, String password) async {
    try {
      authState.value = AuthState.loading;

      final result = await _apiClient.mutate<Map<String, dynamic>>(
        document: r'''
          mutation Login($email: String!, $password: String!) {
            login(email: $email, password: $password) {
              accessToken
              refreshToken
              user {
                id
                email
                firstName
                lastName
                phone
                avatar
                role
                stores {
                  id
                  name
                  role
                }
              }
            }
          }
        ''',
        variables: {'email': email, 'password': password},
        parser: (data) => data['login'] as Map<String, dynamic>,
      );

      return result.when(
        success: (authData) async {
          final tokens = authData;
          final user = authData['user'] as Map<String, dynamic>;

          await _saveSession(
            accessToken: tokens['accessToken'] as String,
            refreshToken: tokens['refreshToken'] as String,
            user: user,
          );

          currentUser.value = UserProfile.fromJson(user);
          authState.value = AuthState.authenticated;
          _tokenSubject.add(tokens['accessToken'] as String);
          return true;
        },
        failure: (error) {
          _logger.e('Login failed: ${error.message}');
          authState.value = AuthState.error;
          return false;
        },
      );
    } catch (e) {
      _logger.e('Login error: $e');
      authState.value = AuthState.error;
      return false;
    }
  }

  /// Login with phone + OTP
  Future<bool> loginWithPhone(String phone, String otp) async {
    try {
      authState.value = AuthState.loading;

      final result = await _apiClient.mutate<Map<String, dynamic>>(
        document: r'''
          mutation LoginWithPhone($phone: String!, $otp: String!) {
            loginWithPhone(phone: $phone, otp: $otp) {
              accessToken
              refreshToken
              user {
                id
                email
                firstName
                lastName
                phone
                avatar
                role
              }
            }
          }
        ''',
        variables: {'phone': phone, 'otp': otp},
        parser: (data) => data['loginWithPhone'] as Map<String, dynamic>,
      );

      return result.when(
        success: (authData) async {
          await _saveSession(
            accessToken: authData['accessToken'] as String,
            refreshToken: authData['refreshToken'] as String,
            user: authData['user'] as Map<String, dynamic>,
          );

          currentUser.value = UserProfile.fromJson(authData['user']);
          authState.value = AuthState.authenticated;
          _tokenSubject.add(authData['accessToken'] as String);
          return true;
        },
        failure: (error) {
          authState.value = AuthState.error;
          return false;
        },
      );
    } catch (e) {
      authState.value = AuthState.error;
      return false;
    }
  }

  /// Request OTP for phone login
  Future<bool> requestOtp(String phone) async {
    final result = await _apiClient.mutate<bool>(
      document: r'''
        mutation RequestOtp($phone: String!) {
          requestOtp(phone: $phone)
        }
      ''',
      variables: {'phone': phone},
      parser: (data) => data['requestOtp'] as bool,
    );

    return result.data ?? false;
  }

  /// Refresh access token
  Future<String?> refreshToken() async {
    final refresh = _storage.refreshToken;
    if (refresh == null) return null;

    try {
      final result = await _apiClient.mutate<Map<String, dynamic>>(
        document: r'''
          mutation RefreshToken($token: String!) {
            refreshToken(token: $token) {
              accessToken
              refreshToken
            }
          }
        ''',
        variables: {'token': refresh},
        parser: (data) => data['refreshToken'] as Map<String, dynamic>,
      );

      return result.when(
        success: (tokens) async {
          final newAccess = tokens['accessToken'] as String;
          final newRefresh = tokens['refreshToken'] as String;
          await _storage.saveTokens(
            accessToken: newAccess,
            refreshToken: newRefresh,
          );
          _tokenSubject.add(newAccess);
          return newAccess;
        },
        failure: (error) {
          _logger.e('Token refresh failed: ${error.message}');
          return null;
        },
      );
    } catch (e) {
      _logger.e('Token refresh error: $e');
      return null;
    }
  }

  /// Logout and clear all session data
  Future<void> logout() async {
    try {
      // Notify server
      await _apiClient.mutate(
        document: r'mutation { logout }',
        parser: (data) => data['logout'],
      );
    } catch (e) {
      _logger.w('Server logout failed: $e');
    } finally {
      await _clearSession();
    }
  }

  Future<void> _saveSession({
    required String accessToken,
    required String refreshToken,
    required Map<String, dynamic> user,
  }) async {
    await _storage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    await _storage.saveUserData(user);
  }

  Future<void> _clearSession() async {
    await _storage.clearAll();
    currentUser.value = null;
    authState.value = AuthState.unauthenticated;
    _tokenSubject.add(null);
  }

  @override
  void onClose() {
    _tokenSubject.close();
    super.onClose();
  }
}

// ─── Auth State ─────────────────────────────────────────────────────

enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error;

  bool get isAuthenticated => this == AuthState.authenticated;
  bool get isLoading => this == AuthState.loading;
  bool get isError => this == AuthState.error;
}

// ─── User Profile ───────────────────────────────────────────────────

class UserProfile {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? avatar;
  final UserRole role;
  final List<StoreAccess> stores;

  UserProfile({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.avatar,
    required this.role,
    this.stores = const [],
  });

  String get fullName => '$firstName $lastName';

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
      role: UserRole.fromString(json['role'] as String),
      stores: (json['stores'] as List<dynamic>?)
              ?.map((s) => StoreAccess.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'avatar': avatar,
        'role': role.name,
        'stores': stores.map((s) => s.toJson()).toList(),
      };
}

enum UserRole {
  superAdmin,
  admin,
  manager,
  staff,
  client;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => UserRole.client,
    );
  }

  bool get isAdmin => this == UserRole.admin || this == UserRole.superAdmin;
  bool get isManagerOrAbove => isAdmin || this == UserRole.manager;
  bool get isStaff => this == UserRole.staff;
}

class StoreAccess {
  final String id;
  final String name;
  final String role;

  StoreAccess({required this.id, required this.name, required this.role});

  factory StoreAccess.fromJson(Map<String, dynamic> json) {
    return StoreAccess(
      id: json['id'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
      };
}
