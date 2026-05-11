import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// Time slot grid picker showing available/selected/booked slots
class TimeSlotGrid extends StatelessWidget {
  final List<TimeSlot> slots;
  final TimeSlot? selectedSlot;
  final Function(TimeSlot) onSlotSelected;
  final String? title;
  final int crossAxisCount;

  const TimeSlotGrid({
    super.key,
    required this.slots,
    this.selectedSlot,
    required this.onSlotSelected,
    this.title,
    this.crossAxisCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    final availableSlots = slots.where((s) => s.isAvailable).toList();
    final bookedSlots = slots.where((s) => !s.isAvailable).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Text(
                  title!,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                // Legend
                _LegendItem(
                  color: RandevTheme.slotAvailableBorder,
                  label: 'Available',
                ),
                const SizedBox(width: 12),
                _LegendItem(
                  color: RandevTheme.slotBookedBorder,
                  label: 'Booked',
                ),
              ],
            ),
          ),
        if (availableSlots.isEmpty)
          _buildNoSlots(),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 2.5,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: availableSlots.length,
          itemBuilder: (context, index) {
            final slot = availableSlots[index];
            final isSelected = selectedSlot?.id == slot.id;

            return _buildSlotCard(slot, isSelected);
          },
        ),
        if (bookedSlots.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Booked',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: bookedSlots.map((s) => _buildBookedSlot(s)).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildSlotCard(TimeSlot slot, bool isSelected) {
    return GestureDetector(
      onTap: () => onSlotSelected(slot),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? RandevTheme.slotSelected
              : RandevTheme.slotAvailable,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? RandevTheme.slotSelectedBorder
                : RandevTheme.slotAvailableBorder.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            slot.startTime,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? RandevTheme.slotSelectedBorder
                  : Colors.grey.shade800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookedSlot(TimeSlot slot) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: RandevTheme.slotBooked,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: RandevTheme.slotBookedBorder.withOpacity(0.3)),
      ),
      child: Text(
        slot.startTime,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: RandevTheme.slotBookedBorder,
          decoration: TextDecoration.lineThrough,
        ),
      ),
    );
  }

  Widget _buildNoSlots() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.schedule, size: 32, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(
            'No available slots',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Time Slot Model ────────────────────────────────────────────────

class TimeSlot {
  final String id;
  final String startTime;
  final String endTime;
  final bool isAvailable;
  final String? reason;

  TimeSlot({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
    this.reason,
  });

  @override
  String toString() => 'TimeSlot($startTime-$endTime, available=$isAvailable)';
}

// ─── Legend ─────────────────────────────────────────────────────────

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
