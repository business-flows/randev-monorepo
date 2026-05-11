// User Models - User, UserRole, ClientProfile
import 'package:freezed_annotation/freezed_annotation.dart';
import 'booking.dart';

part 'user.freezed.dart';
part 'user.g.dart';

// ─── User ───────────────────────────────────────────────────────────

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String email,
    String? phone,
    required String firstName,
    required String lastName,
    String? avatar,
    @Default(UserRole.client) UserRole role,
    @Default(true) bool isActive,
    @Default(false) bool emailVerified,
    @Default(false) bool phoneVerified,
    ClientProfile? clientProfile,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    Map<String, dynamic>? preferences,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

extension UserX on User {
  String get fullName => '$firstName $lastName';
  String get initials => '${firstName[0]}${lastName[0]}'.toUpperCase();
}

// ─── User Role ──────────────────────────────────────────────────────

enum UserRole {
  superAdmin,
  admin,
  manager,
  staff,
  client;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => UserRole.client,
    );
  }

  bool get isAdmin => this == UserRole.superAdmin || this == UserRole.admin;
  bool get isManagerOrAbove => isAdmin || this == UserRole.manager;
  bool get isStaffLevel => this == UserRole.staff || isManagerOrAbove;
}

// ─── Client Profile ─────────────────────────────────────────────────

@freezed
class ClientProfile with _$ClientProfile {
  const factory ClientProfile({
    required String id,
    required String userId,
    @Default([]) List<String> favoriteStoreIds,
    String? defaultPaymentMethod,
    Map<String, dynamic>? notificationPreferences,
    DateTime? lastBookingDate,
    @Default(0) int totalBookings,
    @Default(0.0) double totalSpent,
    @Default([]) List<Booking> recentBookings,
    Map<String, String>? metadata,
  }) = _ClientProfile;

  factory ClientProfile.fromJson(Map<String, dynamic> json) =>
      _$ClientProfileFromJson(json);
}

// ─── Review ─────────────────────────────────────────────────────────

@freezed
class Review with _$Review {
  const factory Review({
    required String id,
    required String storeId,
    required String userId,
    String? bookingId,
    @Default(0) int rating,
    String? comment,
    String? staffReply,
    DateTime? createdAt,
    DateTime? updatedAt,
    User? user,
  }) = _Review;

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
}

// ─── Notification Preferences ───────────────────────────────────────

@freezed
class NotificationPreferences with _$NotificationPreferences {
  const factory NotificationPreferences({
    @Default(true) bool bookingReminders,
    @Default(true) bool bookingUpdates,
    @Default(true) bool promotional,
    @Default(true) bool emailNotifications,
    @Default(true) bool pushNotifications,
    @Default(true) bool smsNotifications,
  }) = _NotificationPreferences;

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferencesFromJson(json);
}
