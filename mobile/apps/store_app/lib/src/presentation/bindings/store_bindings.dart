import 'package:get/get.dart';
import '../controllers/controllers.dart';

// ─── Auth Binding ───────────────────────────────────────────────────

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(() => LoginController());
  }
}

// ─── Calendar Binding ───────────────────────────────────────────────

class CalendarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CalendarController>(() => CalendarController());
    Get.lazyPut<BookingController>(() => BookingController());
  }
}

// ─── Booking Binding ────────────────────────────────────────────────

class BookingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BookingController>(() => BookingController());
  }
}

// ─── Instant Booking Binding ────────────────────────────────────────

class InstantBookingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InstantBookingController>(() => InstantBookingController());
  }
}

// ─── Availability Binding ───────────────────────────────────────────

class AvailabilityBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AvailabilityController>(() => AvailabilityController());
  }
}

// ─── Stats Binding ──────────────────────────────────────────────────

class StatsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StatsController>(() => StatsController());
  }
}
