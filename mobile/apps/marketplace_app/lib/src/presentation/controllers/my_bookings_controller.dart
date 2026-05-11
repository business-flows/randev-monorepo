import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_models/randev_models.dart';

/// Controller for client's bookings list, cancel, reschedule
class MyBookingsController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  final RxList<Booking> upcomingBookings = <Booking>[].obs;
  final RxList<Booking> pastBookings = <Booking>[].obs;
  final Rx<Booking?> selectedBooking = Rx<Booking?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isCancelling = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadBookings();
  }

  Future<void> loadBookings() async {
    isLoading.value = true;
    error.value = '';

    final result = await _apiClient.query(
      document: r'''
        query GetMyBookings {
          myBookings {
            id date startTime endTime status source notes
            store { id name address profileImage }
            staff { id firstName lastName avatar }
            service { id name duration pricing { price } }
          }
        }
      ''',
      parser: (data) {
        final bookings = data['myBookings'] as List<dynamic>;
        return bookings.map((b) => Booking.fromJson(b)).toList();
      },
    );

    result.when(
      success: (bookings) {
        final now = DateTime.now();
        final all = bookings as List<Booking>;

        upcomingBookings.value = all.where((b) {
          return b.date.isAfter(now) ||
              (b.date.year == now.year &&
                  b.date.month == now.month &&
                  b.date.day == now.day);
        }).toList();

        pastBookings.value = all.where((b) => b.date.isBefore(now)).toList();

        isLoading.value = false;
      },
      failure: (err) {
        error.value = err.message;
        isLoading.value = false;
      },
    );
  }

  Future<void> loadBookingDetail(String id) async {
    isLoading.value = true;

    final result = await _apiClient.query(
      document: r'''
        query GetBooking($id: ID!) {
          booking(id: $id) {
            id date startTime endTime status source notes cancellationReason
            store { id name address phone }
            staff { id firstName lastName }
            service { id name duration }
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

  Future<bool> cancelBooking(String id, {String? reason}) async {
    isCancelling.value = true;

    final result = await _apiClient.mutate(
      document: r'''
        mutation CancelBooking($id: ID!, $reason: String) {
          cancelBooking(id: $id, reason: $reason) {
            id status cancellationReason
          }
        }
      ''',
      variables: {'id': id, 'reason': reason},
      parser: (data) => data['cancelBooking'],
    );

    isCancelling.value = false;

    return result.when(
      success: (_) {
        Get.snackbar('Success', 'Booking cancelled');
        loadBookings();
        return true;
      },
      failure: (err) {
        Get.snackbar('Error', err.message);
        return false;
      },
    );
  }

  Future<void> refresh() async => loadBookings();
}
