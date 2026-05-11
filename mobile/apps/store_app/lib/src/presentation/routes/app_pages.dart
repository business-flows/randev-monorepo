import 'package:get/get.dart';

import '../bindings/store_bindings.dart';
import '../screens/screens.dart';

/// Route definitions for Store App
class AppPages {
  AppPages._();

  static const initial = Routes.login;
  static const home = Routes.calendar;

  static final routes = [
    // Auth
    GetPage(
      name: Routes.login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),

    // Main pages
    GetPage(
      name: Routes.calendar,
      page: () => const CalendarScreen(),
      binding: CalendarBinding(),
      children: [
        GetPage(
          name: Routes.dayView,
          page: () => const DayViewScreen(),
        ),
      ],
    ),
    GetPage(
      name: Routes.bookingDetail,
      page: () => const BookingDetailScreen(),
      binding: BookingBinding(),
    ),
    GetPage(
      name: Routes.instantBooking,
      page: () => const InstantBookingScreen(),
      binding: InstantBookingBinding(),
    ),
    GetPage(
      name: Routes.myBookings,
      page: () => const MyBookingsScreen(),
      binding: BookingBinding(),
    ),
    GetPage(
      name: Routes.availability,
      page: () => const AvailabilityScreen(),
      binding: AvailabilityBinding(),
    ),
    GetPage(
      name: Routes.holidayRequest,
      page: () => const HolidayRequestScreen(),
    ),
    GetPage(
      name: Routes.storeStats,
      page: () => const StoreStatsScreen(),
      binding: StatsBinding(),
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsScreen(),
    ),
  ];
}

/// Route paths
abstract class Routes {
  Routes._();

  static const login = '/login';
  static const calendar = '/calendar';
  static const dayView = '/day-view';
  static const bookingDetail = '/booking/:id';
  static const instantBooking = '/instant-booking';
  static const myBookings = '/my-bookings';
  static const availability = '/availability';
  static const holidayRequest = '/holiday-request';
  static const storeStats = '/store-stats';
  static const settings = '/settings';
}
