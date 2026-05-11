import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import '../controllers/booking_controller.dart';
import 'widgets/store_nav_scaffold.dart';
import '../routes/app_pages.dart';

/// Staff's own bookings list
class MyBookingsScreen extends GetView<BookingController> {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadMyBookings();
    });

    return StoreNavScaffold(
      currentIndex: 1,
      body: Scaffold(
        appBar: AppBar(
          title: Text('My Bookings', style: GoogleFonts.poppins()),
        ),
        body: RefreshIndicator(
          onRefresh: controller.loadMyBookings,
          child: Obx(() {
            if (controller.isLoading.value && controller.myBookings.isEmpty) {
              return const SkeletonList(itemCount: 5, itemHeight: 100);
            }

            if (controller.error.value.isNotEmpty) {
              return ErrorView.network(
                message: controller.error.value,
                onRetry: controller.loadMyBookings,
              );
            }

            if (controller.myBookings.isEmpty) {
              return ErrorView.empty(
                message: 'No bookings assigned to you',
                onRefresh: controller.loadMyBookings,
              );
            }

            return _buildBookingsList();
          }),
        ),
      ),
    );
  }

  Widget _buildBookingsList() {
    // Group by date
    final grouped = <DateTime, List<Booking>>{};
    for (final booking in controller.myBookings) {
      final key = DateTime(booking.date.year, booking.date.month, booking.date.day);
      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(booking);
    }

    final sortedDates = grouped.keys.toList()..sort();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedDates.length,
      itemBuilder: (context, index) {
        final date = sortedDates[index];
        final bookings = grouped[date]!..sort((a, b) => a.startTime.compareTo(b.startTime));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                _formatDate(date),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            ...bookings.map((booking) => BookingCard(
                  booking: booking,
                  onTap: () => Get.toNamed('/booking/${booking.id}'),
                  onConfirm: booking.status == BookingStatus.pending
                      ? () => controller.confirmBooking(booking.id)
                      : null,
                  onComplete: booking.status == BookingStatus.confirmed
                      ? () => controller.completeBooking(booking.id)
                      : null,
                  onCancel: booking.isCancellable
                      ? () => controller.cancelBooking(booking.id)
                      : null,
                )),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final check = DateTime(date.year, date.month, date.day);

    if (check == today) return 'Today';
    if (check == tomorrow) return 'Tomorrow';
    return '${date.day}/${date.month}/${date.year}';
  }
}
