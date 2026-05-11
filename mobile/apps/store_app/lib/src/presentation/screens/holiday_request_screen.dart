import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:intl/intl.dart';
import 'package:randev_models/randev_models.dart';

/// Holiday request screen for time off
class HolidayRequestScreen extends StatefulWidget {
  const HolidayRequestScreen({super.key});

  @override
  State<HolidayRequestScreen> createState() => _HolidayRequestScreenState();
}

class _HolidayRequestScreenState extends State<HolidayRequestScreen> {
  DateTime? startDate;
  DateTime? endDate;
  final reasonController = TextEditingController();
  bool isSubmitting = false;

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Request Time Off', style: GoogleFonts.poppins()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Dates',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _buildDateSelector(
              label: 'Start Date',
              date: startDate,
              onSelect: () => _pickDate(isStart: true),
            ),
            const SizedBox(height: 12),
            _buildDateSelector(
              label: 'End Date',
              date: endDate,
              onSelect: () => _pickDate(isStart: false),
            ),
            const SizedBox(height: 24),
            AppInput(
              label: 'Reason (Optional)',
              hint: 'e.g., Vacation, Sick leave...',
              controller: reasonController,
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            if (startDate != null && endDate != null)
              AppCard.outlined(
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade400),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Requesting ${endDate!.difference(startDate!).inDays + 1} day(s) off',
                        style: GoogleFonts.poppins(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            AppButton.filled(
              label: 'Submit Request',
              onPressed: _canSubmit ? _submitRequest : null,
              isLoading: isSubmitting,
              isFullWidth: true,
              size: AppButtonSize.large,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector({
    required String label,
    required DateTime? date,
    required VoidCallback onSelect,
  }) {
    return AppCard.outlined(
      onTap: onSelect,
      child: Row(
        children: [
          Icon(
            Icons.calendar_today,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  date != null
                      ? DateFormat('EEEE, MMM d, yyyy').format(date)
                      : 'Select date',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: date != null ? FontWeight.w500 : FontWeight.w400,
                    color: date != null ? Colors.black87 : Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.grey.shade400),
        ],
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        if (isStart) {
          startDate = date;
          if (endDate != null && endDate!.isBefore(startDate!)) {
            endDate = null;
          }
        } else {
          endDate = date;
        }
      });
    }
  }

  bool get _canSubmit => startDate != null && endDate != null && !isSubmitting;

  void _submitRequest() {
    // Use the availability controller
    final controller = Get.find<AvailabilityController>();
    controller.requestHoliday(
      startDate: startDate!,
      endDate: endDate!,
      reason: reasonController.text.isEmpty ? null : reasonController.text,
    );
    Get.back();
  }
}
