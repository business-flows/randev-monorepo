import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import '../controllers/booking_controller.dart';

/// Booking detail screen with actions (confirm, complete, cancel)
class BookingDetailScreen extends GetView<BookingController> {
  const BookingDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookingId = Get.parameters['id'] ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.selectedBooking.value?.id != bookingId) {
        controller.loadBooking(bookingId);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Booking Details', style: GoogleFonts.poppins()),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: LoadingIndicator());
        }

        final booking = controller.selectedBooking.value;
        if (booking == null) {
          return ErrorView.empty(
            message: 'Booking not found',
            onRefresh: () => controller.loadBooking(bookingId),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusHeader(booking),
              const SizedBox(height: 24),
              _buildClientInfo(booking),
              const SizedBox(height: 16),
              _buildServiceInfo(booking),
              const SizedBox(height: 16),
              _buildStaffInfo(booking),
              const SizedBox(height: 16),
              _buildTimeInfo(booking),
              if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildNotes(booking),
              ],
              const SizedBox(height: 32),
              _buildActions(booking),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStatusHeader(Booking booking) {
    final color = booking.statusColor ?? Colors.grey;
    return AppCard.elevated(
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.statusLabel.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  'Booking #${booking.id.substring(0, 8)}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Via ${booking.source.name}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientInfo(Booking booking) {
    return _buildSection(
      'Client',
      child: Row(
        children: [
          StaffAvatar(
            name: booking.client?.fullName ?? 'U',
            size: 48,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.client?.fullName ?? 'Unknown',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (booking.client?.phone != null)
                  Text(
                    booking.client!.phone!,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ),
          if (booking.client?.phone != null)
            IconButton(
              icon: Icon(Icons.phone, color: Colors.green.shade600),
              onPressed: () {},
            ),
        ],
      ),
    );
  }

  Widget _buildServiceInfo(Booking booking) {
    return _buildSection(
      'Service',
      child: ServiceTile(
        name: booking.service?.name ?? 'Unknown Service',
        duration: booking.service?.duration ?? const Duration(minutes: 30),
        prices: booking.service?.pricing.map((p) => p.price).toList() ?? [],
        onTap: null,
      ),
    );
  }

  Widget _buildStaffInfo(Booking booking) {
    return _buildSection(
      'Staff Member',
      child: StaffListItem(
        name: booking.staff?.fullName ?? 'Any Staff',
        imageUrl: booking.staff?.avatar,
        jobTitle: booking.staff?.jobTitle,
      ),
    );
  }

  Widget _buildTimeInfo(Booking booking) {
    return _buildSection(
      'Date & Time',
      child: Column(
        children: [
          _buildInfoRow(Icons.calendar_today, DateFormat('EEEE, MMMM d, yyyy').format(booking.date)),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.access_time, booking.displayTime),
        ],
      ),
    );
  }

  Widget _buildNotes(Booking booking) {
    return _buildSection(
      'Notes',
      child: Text(
        booking.notes!,
        style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade700),
      ),
    );
  }

  Widget _buildActions(Booking booking) {
    return Column(
      children: [
        if (booking.status == BookingStatus.pending)
          AppButton.filled(
            label: 'Confirm Booking',
            onPressed: () => controller.confirmBooking(booking.id),
            isLoading: controller.isLoading.value,
            isFullWidth: true,
            icon: const Icon(Icons.check_circle_outline, size: 18),
          ),
        if (booking.status == BookingStatus.confirmed) ...[
          AppButton.filled(
            label: 'Mark as Completed',
            onPressed: () => controller.completeBooking(booking.id),
            isLoading: controller.isLoading.value,
            isFullWidth: true,
            icon: const Icon(Icons.done_all, size: 18),
          ),
          const SizedBox(height: 12),
        ],
        if (booking.isCancellable) ...[
          if (booking.status != BookingStatus.pending) const SizedBox(height: 12),
          AppButton.danger(
            label: 'Cancel Booking',
            onPressed: () => _showCancelDialog(booking.id),
            isFullWidth: true,
          ),
        ],
      ],
    );
  }

  void _showCancelDialog(String bookingId) {
    final reasonController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: Text('Cancel Booking', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Are you sure you want to cancel this booking?',
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            const SizedBox(height: 12),
            AppInput(
              label: 'Reason (optional)',
              hint: 'Enter cancellation reason',
              controller: reasonController,
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Keep'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.cancelBooking(
                bookingId,
                reason: reasonController.text.isEmpty
                    ? null
                    : reasonController.text,
              );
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

  Widget _buildSection(String title, {required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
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
        Text(
          text,
          style: GoogleFonts.poppins(fontSize: 14),
        ),
      ],
    );
  }
}
