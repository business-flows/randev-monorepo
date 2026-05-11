import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import 'package:intl/intl.dart';
import '../controllers/my_bookings_controller.dart';
import 'widgets/market_nav_scaffold.dart';
import '../routes/app_pages.dart';

/// Client's upcoming + past bookings screen
class MyBookingsScreen extends GetView<MyBookingsController> {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadBookings();
    });

    return MarketNavScaffold(
      currentIndex: 2,
      title: 'My Bookings',
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              unselectedLabelStyle: GoogleFonts.poppins(),
              tabs: const [
                Tab(text: 'Upcoming'),
                Tab(text: 'Past'),
              ],
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const SkeletonList(itemCount: 5, itemHeight: 100);
                }

                return TabBarView(
                  children: [
                    _buildBookingsList(
                      controller.upcomingBookings,
                      emptyTitle: 'No upcoming bookings',
                      emptyMessage: 'Book your first appointment!',
                      showActions: true,
                    ),
                    _buildBookingsList(
                      controller.pastBookings,
                      emptyTitle: 'No past bookings',
                      emptyMessage: 'Your completed appointments will appear here.',
                      showActions: false,
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingsList(
    List<Booking> bookings, {
    required String emptyTitle,
    required String emptyMessage,
    required bool showActions,
  }) {
    if (bookings.isEmpty) {
      return ErrorView.empty(
        title: emptyTitle,
        message: emptyMessage,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _buildBookingCard(booking, showActions);
      },
    );
  }

  Widget _buildBookingCard(Booking booking, bool showActions) {
    final statusColor = switch (booking.status) {
      BookingStatus.pending => const Color(0xFFFFA000),
      BookingStatus.confirmed => const Color(0xFF1976D2),
      BookingStatus.completed => const Color(0xFF388E3C),
      BookingStatus.cancelled => const Color(0xFFD32F2F),
      _ => Colors.grey,
    };

    return AppCard(
      onTap: () => Get.toNamed('/my-bookings/${booking.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  booking.status.name.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                DateFormat('MMM d, yyyy').format(booking.date),
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: booking.store?.profileImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          booking.store!.profileImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Icon(Icons.store, color: Colors.grey.shade400),
                        ),
                      )
                    : Icon(Icons.store, color: Colors.grey.shade400),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.service?.name ?? 'Service',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      booking.store?.name ?? 'Store',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '${booking.startTime}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showActions && booking.isCancellable) ...[
            const SizedBox(height: 12),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showCancelDialog(booking.id),
                  icon: Icon(Icons.cancel_outlined, size: 16, color: Colors.red.shade400),
                  label: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.red.shade400),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showCancelDialog(String bookingId) {
    Get.dialog(
      AlertDialog(
        title: Text('Cancel Booking', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text(
          'Are you sure you want to cancel this booking?',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Keep'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.cancelBooking(bookingId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(Get.context!).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );
  }
}
