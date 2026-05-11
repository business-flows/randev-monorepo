import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import 'package:intl/intl.dart';
import '../controllers/my_bookings_controller.dart';

/// Booking detail screen for client to view, cancel, reschedule
class BookingDetailScreen extends GetView<MyBookingsController> {
  const BookingDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookingId = Get.parameters['id'] ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.selectedBooking.value?.id != bookingId) {
        controller.loadBookingDetail(bookingId);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Booking Details', style: GoogleFonts.poppins()),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: LoadingIndicator());
        }

        final booking = controller.selectedBooking.value;
        if (booking == null) {
          return ErrorView.empty(message: 'Booking not found');
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusCard(booking),
              const SizedBox(height: 24),
              _buildStoreSection(booking),
              const SizedBox(height: 16),
              _buildServiceSection(booking),
              const SizedBox(height: 16),
              _buildDateTimeSection(booking),
              const SizedBox(height: 16),
              if (booking.notes != null) _buildNotesSection(booking),
              const SizedBox(height: 32),
              if (booking.isCancellable)
                AppButton.danger(
                  label: 'Cancel Booking',
                  onPressed: () => _showCancelDialog(booking.id),
                  isLoading: controller.isCancelling.value,
                  isFullWidth: true,
                ),
              const SizedBox(height: 32),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStatusCard(Booking booking) {
    final statusColor = switch (booking.status) {
      BookingStatus.pending => const Color(0xFFFFA000),
      BookingStatus.confirmed => const Color(0xFF1976D2),
      BookingStatus.completed => const Color(0xFF388E3C),
      BookingStatus.cancelled => const Color(0xFFD32F2F),
      _ => Colors.grey,
    };

    return AppCard.elevated(
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.status.name.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
                Text(
                  'Booking #${booking.id.substring(0, 8)}',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreSection(Booking booking) {
    return _buildSection(
      'Store',
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: booking.store?.profileImage != null
                ? Image.network(booking.store!.profileImage!, fit: BoxFit.cover)
                : Icon(Icons.store, color: Colors.grey.shade400),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.store?.name ?? 'Unknown Store',
                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                Text(
                  booking.store?.address ?? '',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          if (booking.store?.phone != null)
            IconButton(
              icon: Icon(Icons.phone, color: Colors.green.shade600),
              onPressed: () {},
            ),
        ],
      ),
    );
  }

  Widget _buildServiceSection(Booking booking) {
    return _buildSection(
      'Service',
      child: ServiceTile(
        name: booking.service?.name ?? 'Unknown',
        duration: booking.service?.duration ?? const Duration(minutes: 30),
        onTap: null,
      ),
    );
  }

  Widget _buildDateTimeSection(Booking booking) {
    return _buildSection(
      'Date & Time',
      child: Column(
        children: [
          _buildInfoRow(Icons.calendar_today, DateFormat('EEEE, MMMM d, yyyy').format(booking.date)),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.access_time, '${booking.startTime} - ${booking.endTime}'),
        ],
      ),
    );
  }

  Widget _buildNotesSection(Booking booking) {
    return _buildSection(
      'Notes',
      child: Text(
        booking.notes!,
        style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade700),
      ),
    );
  }

  Widget _buildSection(String title, {required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(text, style: GoogleFonts.poppins(fontSize: 14)),
      ],
    );
  }

  void _showCancelDialog(String bookingId) {
    Get.dialog(
      AlertDialog(
        title: Text('Cancel Booking', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text('Are you sure?', style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Keep')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.cancelBooking(bookingId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(Get.context!).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
