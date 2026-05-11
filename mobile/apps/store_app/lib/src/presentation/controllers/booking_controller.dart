import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_models/randev_models.dart';

/// Controller for booking CRUD operations
class BookingController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  final RxList<Booking> myBookings = <Booking>[].obs;
  final Rx<Booking?> selectedBooking = Rx<Booking?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  /// Load single booking detail
  Future<void> loadBooking(String id) async {
    isLoading.value = true;
    error.value = '';

    final result = await _apiClient.query<Booking>(
      document: r'''
        query GetBooking($id: ID!) {
          booking(id: $id) {
            id date startTime endTime status source notes cancellationReason
            client { id firstName lastName phone email }
            staff { id firstName lastName avatar }
            service { id name duration pricing { price } }
            payment { status amount }
          }
        }
      ''',
      variables: {'id': id},
      parser: (data) => Booking.fromJson(data['booking'] as Map<String, dynamic>),
    );

    result.when(
      success: (booking) {
        selectedBooking.value = booking;
        isLoading.value = false;
      },
      failure: (err) {
        error.value = err.message;
        isLoading.value = false;
      },
    );
  }

  /// Confirm a pending booking
  Future<bool> confirmBooking(String id) async {
    isLoading.value = true;

    final result = await _apiClient.mutate<Booking>(
      document: r'''
        mutation ConfirmBooking($id: ID!) {
          confirmBooking(id: $id) {
            id status
          }
        }
      ''',
      variables: {'id': id},
      parser: (data) => Booking.fromJson(data['confirmBooking'] as Map<String, dynamic>),
    );

    isLoading.value = false;

    return result.when(
      success: (booking) {
        selectedBooking.value = booking;
        refreshMyBookings();
        Get.snackbar('Success', 'Booking confirmed');
        return true;
      },
      failure: (err) {
        Get.snackbar('Error', err.message);
        return false;
      },
    );
  }

  /// Complete a confirmed booking
  Future<bool> completeBooking(String id) async {
    isLoading.value = true;

    final result = await _apiClient.mutate<Booking>(
      document: r'''
        mutation CompleteBooking($id: ID!) {
          completeBooking(id: $id) {
            id status
          }
        }
      ''',
      variables: {'id': id},
      parser: (data) => Booking.fromJson(data['completeBooking'] as Map<String, dynamic>),
    );

    isLoading.value = false;

    return result.when(
      success: (booking) {
        selectedBooking.value = booking;
        refreshMyBookings();
        Get.snackbar('Success', 'Booking marked as completed');
        return true;
      },
      failure: (err) {
        Get.snackbar('Error', err.message);
        return false;
      },
    );
  }

  /// Cancel a booking
  Future<bool> cancelBooking(String id, {String? reason}) async {
    isLoading.value = true;

    final result = await _apiClient.mutate<Booking>(
      document: r'''
        mutation CancelBooking($id: ID!, $reason: String) {
          cancelBooking(id: $id, reason: $reason) {
            id status cancellationReason
          }
        }
      ''',
      variables: {'id': id, 'reason': reason},
      parser: (data) => Booking.fromJson(data['cancelBooking'] as Map<String, dynamic>),
    );

    isLoading.value = false;

    return result.when(
      success: (booking) {
        selectedBooking.value = booking;
        refreshMyBookings();
        Get.snackbar('Success', 'Booking cancelled');
        return true;
      },
      failure: (err) {
        Get.snackbar('Error', err.message);
        return false;
      },
    );
  }

  /// Load current staff's bookings
  Future<void> loadMyBookings() async {
    isLoading.value = true;

    final result = await _apiClient.query<List<Booking>>(
      document: r'''
        query GetMyBookings($status: BookingStatus) {
          myBookings(status: $status) {
            id date startTime endTime status
            client { id firstName lastName phone }
            service { id name duration }
          }
        }
      ''',
      parser: (data) {
        final bookings = data['myBookings'] as List<dynamic>;
        return bookings
            .map((b) => Booking.fromJson(b as Map<String, dynamic>))
            .toList();
      },
    );

    result.when(
      success: (bookings) {
        myBookings.value = bookings;
        isLoading.value = false;
      },
      failure: (err) {
        error.value = err.message;
        isLoading.value = false;
      },
    );
  }

  void refreshMyBookings() => loadMyBookings();
}
