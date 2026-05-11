// Booking Models - Booking, BookingStatus, BookingSource, TimeSlot
import 'package:freezed_annotation/freezed_annotation.dart';
import 'business.dart';
import 'user.dart';

part 'booking.freezed.dart';
part 'booking.g.dart';

// ─── Booking ────────────────────────────────────────────────────────

@freezed
class Booking with _$Booking {
  const factory Booking({
    required String id,
    required String storeId,
    String? staffId,
    required String clientId,
    required String serviceId,
    required DateTime date,
    required String startTime,
    required String endTime,
    required BookingStatus status,
    @Default(BookingSource.app) BookingSource source,
    ClientProfile? client,
    Staff? staff,
    Service? service,
    Store? store,
    String? notes,
    String? cancellationReason,
    PaymentInfo? payment,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? reminderSentAt,
    @Default(false) bool isRecurring,
    String? recurringGroupId,
  }) = _Booking;

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);
}

extension BookingX on Booking {
  String get displayTime => '$startTime - $endTime';
  bool get isUpcoming => date.isAfter(DateTime.now()) || _isToday;
  bool get isPast => date.isBefore(DateTime.now()) && !_isToday;
  bool get isCancellable =>
      status == BookingStatus.confirmed || status == BookingStatus.pending;
  bool get isConfirmed => status == BookingStatus.confirmed;
  bool get isCompleted => status == BookingStatus.completed;

  bool get _isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Color? get statusColor => switch (status) {
    BookingStatus.pending => const Color(0xFFFFA000),
    BookingStatus.confirmed => const Color(0xFF1976D2),
    BookingStatus.completed => const Color(0xFF388E3C),
    BookingStatus.cancelled => const Color(0xFFD32F2F),
    BookingStatus.noShow => const Color(0xFF757575),
    BookingStatus.inProgress => const Color(0xFF7B1FA2),
  };

  String get statusLabel => switch (status) {
    BookingStatus.pending => 'Pending',
    BookingStatus.confirmed => 'Confirmed',
    BookingStatus.completed => 'Completed',
    BookingStatus.cancelled => 'Cancelled',
    BookingStatus.noShow => 'No Show',
    BookingStatus.inProgress => 'In Progress',
  };
}

// ─── Booking Status ─────────────────────────────────────────────────

enum BookingStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
  noShow;

  static BookingStatus fromString(String value) {
    return BookingStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => BookingStatus.pending,
    );
  }
}

// ─── Booking Source ─────────────────────────────────────────────────

enum BookingSource {
  app,
  web,
  walkIn,
  phone,
  marketplace,
  thirdParty;

  static BookingSource fromString(String value) {
    return BookingSource.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => BookingSource.app,
    );
  }
}

// ─── Time Slot ──────────────────────────────────────────────────────

@freezed
class TimeSlot with _$TimeSlot {
  const factory TimeSlot({
    required String id,
    required String startTime,
    required String endTime,
    required bool isAvailable,
    String? staffId,
    DateTime? date,
    String? reason,
  }) = _TimeSlot;

  factory TimeSlot.fromJson(Map<String, dynamic> json) =>
      _$TimeSlotFromJson(json);
}

// ─── Payment Info ───────────────────────────────────────────────────

@freezed
class PaymentInfo with _$PaymentInfo {
  const factory PaymentInfo({
    String? id,
    @Default(PaymentStatus.pending) PaymentStatus status,
    double? amount,
    String? currency,
    String? method,
    DateTime? paidAt,
    String? transactionId,
  }) = _PaymentInfo;

  factory PaymentInfo.fromJson(Map<String, dynamic> json) =>
      _$PaymentInfoFromJson(json);
}

enum PaymentStatus { pending, paid, refunded, failed, partial }

// Placeholder for Color
class Color {
  final int value;
  const Color(this.value);
}
