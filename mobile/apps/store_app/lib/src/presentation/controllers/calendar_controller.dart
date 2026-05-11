import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_models/randev_models.dart';
import 'package:randev_ui/randev_ui.dart';

/// Controller for calendar view with booking management
class CalendarController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  // Date state
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final Rx<DateTime> currentWeekStart = DateTime.now().obs;
  final Rx<CalendarView> currentView = CalendarView.week.obs;

  // Booking data
  final RxList<Booking> bookings = <Booking>[].obs;
  final RxMap<DateTime, List<CalendarEvent>> calendarEvents =
      <DateTime, List<CalendarEvent>>{}.obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  // Staff columns for day view
  final RxList<String> staffNames = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    currentWeekStart.value = _weekStart(DateTime.now());
    _loadBookings();
  }

  void onDateSelected(DateTime date) {
    selectedDate.value = date;
    _loadBookings();
  }

  void onWeekChanged(DateTime weekStart) {
    currentWeekStart.value = weekStart;
    _loadBookings();
  }

  void toggleView() {
    currentView.value = currentView.value == CalendarView.week
        ? CalendarView.day
        : CalendarView.week;
  }

  void goToToday() {
    selectedDate.value = DateTime.now();
    currentWeekStart.value = _weekStart(DateTime.now());
    _loadBookings();
  }

  DateTime _weekStart(DateTime date) {
    final daysSinceMonday = date.weekday - DateTime.monday;
    return DateTime(date.year, date.month, date.day - daysSinceMonday);
  }

  Future<void> _loadBookings() async {
    isLoading.value = true;
    error.value = '';

    final start = currentWeekStart.value;
    final end = start.add(const Duration(days: 6));

    final result = await _apiClient.query<List<Booking>>(
      document: r'''
        query GetBookings($storeId: ID!, $startDate: Date!, $endDate: Date!) {
          bookings(
            storeId: $storeId
            startDate: $startDate
            endDate: $endDate
          ) {
            id
            date
            startTime
            endTime
            status
            source
            notes
            client { id firstName lastName phone }
            staff { id firstName lastName }
            service { id name duration }
          }
        }
      ''',
      variables: {
        'storeId': 'current_store',
        'startDate': DateFormat('yyyy-MM-dd').format(start),
        'endDate': DateFormat('yyyy-MM-dd').format(end),
      },
      parser: (data) {
        final bookings = data['bookings'] as List<dynamic>;
        return bookings
            .map((b) => Booking.fromJson(b as Map<String, dynamic>))
            .toList();
      },
    );

    result.when(
      success: (loadedBookings) {
        bookings.value = loadedBookings;
        _convertToCalendarEvents(loadedBookings);
        _extractStaffNames(loadedBookings);
        isLoading.value = false;
      },
      failure: (err) {
        error.value = err.message;
        isLoading.value = false;
      },
    );
  }

  void _convertToCalendarEvents(List<Booking> bookings) {
    final events = <DateTime, List<CalendarEvent>>{};

    for (final booking in bookings) {
      final key = DateTime(booking.date.year, booking.date.month, booking.date.day);
      events.putIfAbsent(key, () => []);

      events[key]!.add(CalendarEvent(
        id: booking.id,
        title: booking.client?.fullName ?? 'Unknown',
        subtitle: booking.service?.name,
        startTime: booking.startTime,
        endTime: booking.endTime,
        color: booking.statusColor,
        data: {'bookingId': booking.id},
      ));
    }

    calendarEvents.value = events;
  }

  void _extractStaffNames(List<Booking> bookings) {
    final names = bookings
        .where((b) => b.staff != null)
        .map((b) => b.staff!.fullName)
        .toSet()
        .toList();
    staffNames.value = names;
  }

  /// Pull to refresh
  Future<void> refresh() async {
    await _loadBookings();
  }
}
