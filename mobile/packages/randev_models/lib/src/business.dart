// Business Models - Business, Store, Staff, Service, ServiceCategory
import 'package:freezed_annotation/freezed_annotation.dart';

part 'business.freezed.dart';
part 'business.g.dart';

// ─── Business ───────────────────────────────────────────────────────

@freezed
class Business with _$Business {
  const factory Business({
    required String id,
    required String name,
    String? description,
    String? logo,
    String? bannerImage,
    String? email,
    String? phone,
    String? website,
    @Default(BusinessStatus.pending) BusinessStatus status,
    required DateTime createdAt,
    DateTime? updatedAt,
    @Default([]) List<Store> stores,
    @Default([]) List<BusinessCategory> categories,
  }) = _Business;

  factory Business.fromJson(Map<String, dynamic> json) =>
      _$BusinessFromJson(json);
}

enum BusinessStatus { active, pending, suspended, inactive }

// ─── Store ──────────────────────────────────────────────────────────

@freezed
class Store with _$Store {
  const factory Store({
    required String id,
    required String name,
    required String businessId,
    String? description,
    String? address,
    String? city,
    String? country,
    double? latitude,
    double? longitude,
    String? phone,
    String? email,
    String? coverImage,
    String? profileImage,
    @Default(0.0) double rating,
    @Default(0) int reviewCount,
    @Default(true) bool isOpen,
    @Default(StoreStatus.active) StoreStatus status,
    required DateTime createdAt,
    @Default([]) List<Service> services,
    @Default([]) List<Staff> staff,
    WorkingHours? workingHours,
  }) = _Store;

  factory Store.fromJson(Map<String, dynamic> json) => _$StoreFromJson(json);
}

enum StoreStatus { active, pending, suspended, closed }

// ─── Staff ──────────────────────────────────────────────────────────

@freezed
class Staff with _$Staff {
  const factory Staff({
    required String id,
    required String storeId,
    required String firstName,
    required String lastName,
    String? email,
    String? phone,
    String? avatar,
    String? bio,
    String? jobTitle,
    @Default([]) List<String> specialties,
    @Default(0.0) double rating,
    @Default(0) int reviewCount,
    @Default(true) bool isActive,
    WorkingHours? workingHours,
    @Default([]) List<AvailabilitySlot> availability,
  }) = _Staff;

  factory Staff.fromJson(Map<String, dynamic> json) => _$StaffFromJson(json);
}

extension StaffX on Staff {
  String get fullName => '$firstName $lastName';
  String get displayName => fullName;
}

// ─── Service ────────────────────────────────────────────────────────

@freezed
class Service with _$Service {
  const factory Service({
    required String id,
    required String storeId,
    String? categoryId,
    required String name,
    String? description,
    required Duration duration,
    @Default([]) List<PricingTier> pricing,
    String? image,
    @Default(true) bool isActive,
    @Default(0) int bookingCount,
    ServiceCategory? category,
  }) = _Service;

  factory Service.fromJson(Map<String, dynamic> json) =>
      _$ServiceFromJson(json);
}

@freezed
class PricingTier with _$PricingTier {
  const factory PricingTier({
    required String id,
    required double price,
    String? staffLevel,
    String? description,
  }) = _PricingTier;

  factory PricingTier.fromJson(Map<String, dynamic> json) =>
      _$PricingTierFromJson(json);
}

// ─── Service Category ───────────────────────────────────────────────

@freezed
class ServiceCategory with _$ServiceCategory {
  const factory ServiceCategory({
    required String id,
    required String name,
    String? icon,
    String? color,
    String? parentId,
    @Default(0) int sortOrder,
    @Default([]) List<ServiceCategory> subcategories,
  }) = _ServiceCategory;

  factory ServiceCategory.fromJson(Map<String, dynamic> json) =>
      _$ServiceCategoryFromJson(json);
}

@freezed
class BusinessCategory with _$BusinessCategory {
  const factory BusinessCategory({
    required String id,
    required String name,
    String? icon,
    String? color,
  }) = _BusinessCategory;

  factory BusinessCategory.fromJson(Map<String, dynamic> json) =>
      _$BusinessCategoryFromJson(json);
}

// ─── Working Hours ──────────────────────────────────────────────────

@freezed
class WorkingHours with _$WorkingHours {
  const factory WorkingHours({
    @Default([]) List<DaySchedule> schedule,
  }) = _WorkingHours;

  factory WorkingHours.fromJson(Map<String, dynamic> json) =>
      _$WorkingHoursFromJson(json);
}

@freezed
class DaySchedule with _$DaySchedule {
  const factory DaySchedule({
    required DayOfWeek day,
    @Default([]) List<TimeRange> slots,
    @Default(false) bool isOpen,
  }) = _DaySchedule;

  factory DaySchedule.fromJson(Map<String, dynamic> json) =>
      _$DayScheduleFromJson(json);
}

@freezed
class TimeRange with _$TimeRange {
  const factory TimeRange({
    required String start,
    required String end,
  }) = _TimeRange;

  factory TimeRange.fromJson(Map<String, dynamic> json) =>
      _$TimeRangeFromJson(json);
}

enum DayOfWeek {
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday;

  static DayOfWeek fromDateTime(DateTime dt) {
    switch (dt.weekday) {
      case DateTime.monday: return DayOfWeek.monday;
      case DateTime.tuesday: return DayOfWeek.tuesday;
      case DateTime.wednesday: return DayOfWeek.wednesday;
      case DateTime.thursday: return DayOfWeek.thursday;
      case DateTime.friday: return DayOfWeek.friday;
      case DateTime.saturday: return DayOfWeek.saturday;
      case DateTime.sunday: return DayOfWeek.sunday;
      default: return DayOfWeek.monday;
    }
  }
}

// ─── Availability ───────────────────────────────────────────────────

@freezed
class AvailabilitySlot with _$AvailabilitySlot {
  const factory AvailabilitySlot({
    required String id,
    required String staffId,
    required DateTime date,
    required String startTime,
    required String endTime,
    @Default(true) bool isAvailable,
    String? reason,
  }) = _AvailabilitySlot;

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) =>
      _$AvailabilitySlotFromJson(json);
}

@freezed
class Holiday with _$Holiday {
  const factory Holiday({
    required String id,
    required String storeId,
    required DateTime startDate,
    required DateTime endDate,
    String? reason,
    HolidayStatus? status,
    String? requestedBy,
    DateTime? approvedAt,
  }) = _Holiday;

  factory Holiday.fromJson(Map<String, dynamic> json) =>
      _$HolidayFromJson(json);
}

enum HolidayStatus { pending, approved, rejected, cancelled }
