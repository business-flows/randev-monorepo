import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_models/randev_models.dart';

/// Booking list item card showing booking details with status
class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onTap;
  final VoidCallback? onConfirm;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;
  final bool showActions;
  final EdgeInsets margin;

  const BookingCard({
    super.key,
    required this.booking,
    this.onTap,
    this.onConfirm,
    this.onComplete,
    this.onCancel,
    this.showActions = true,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  Color get _statusColor {
    return switch (booking.status) {
      BookingStatus.pending => const Color(0xFFFFA000),
      BookingStatus.confirmed => const Color(0xFF1976D2),
      BookingStatus.inProgress => const Color(0xFF7B1FA2),
      BookingStatus.completed => const Color(0xFF388E3C),
      BookingStatus.cancelled => const Color(0xFFD32F2F),
      BookingStatus.noShow => const Color(0xFF757575),
    };
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    booking.status.name.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _statusColor,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  booking.displayTime,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              booking.client?.fullName ?? 'Unknown Client',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              booking.service?.name ?? 'Unknown Service',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
            if (booking.staff != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.person_outline, size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    booking.staff!.fullName,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
            if (showActions && _hasActions) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (booking.status == BookingStatus.pending && onConfirm != null)
                    TextButton.icon(
                      onPressed: onConfirm,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: Text('Confirm', style: GoogleFonts.poppins(fontSize: 12)),
                    ),
                  if (booking.status == BookingStatus.confirmed && onComplete != null)
                    TextButton.icon(
                      onPressed: onComplete,
                      icon: const Icon(Icons.done_all, size: 18),
                      label: Text('Complete', style: GoogleFonts.poppins(fontSize: 12)),
                    ),
                  if (booking.isCancellable && onCancel != null)
                    TextButton.icon(
                      onPressed: onCancel,
                      icon: Icon(Icons.cancel_outlined, size: 18, color: Colors.red.shade400),
                      label: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.red.shade400,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool get _hasActions =>
      (booking.status == BookingStatus.pending && onConfirm != null) ||
      (booking.status == BookingStatus.confirmed && onComplete != null) ||
      (booking.isCancellable && onCancel != null);
}

// ─── Compact Booking Card ───────────────────────────────────────────

class CompactBookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onTap;

  const CompactBookingCard({super.key, required this.booking, this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (booking.status) {
      BookingStatus.pending => const Color(0xFFFFA000),
      BookingStatus.confirmed => const Color(0xFF1976D2),
      BookingStatus.inProgress => const Color(0xFF7B1FA2),
      BookingStatus.completed => const Color(0xFF388E3C),
      BookingStatus.cancelled => const Color(0xFFD32F2F),
      BookingStatus.noShow => const Color(0xFF757575),
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: statusColor.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: statusColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.startTime,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    booking.client?.fullName ?? '',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Text(
              booking.status.name.substring(0, 1).toUpperCase() +
                  booking.status.name.substring(1),
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
