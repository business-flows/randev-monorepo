import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:randev_ui/randev_ui.dart';

/// Detailed day view with all staff columns
class DayViewScreen extends StatelessWidget {
  const DayViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.now(); // Get from arguments in real app

    return Scaffold(
      appBar: AppBar(
        title: Text(
          DateFormat('EEEE, MMM d').format(date),
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: CalendarWidget(
        selectedDate: date,
        view: CalendarView.day,
        onDateSelected: (_) {},
        staffColumns: const ['Sarah', 'John', 'Emma', 'Mike'],
        timeSlotHeight: 80,
        onSlotLongPress: () => Get.toNamed('/instant-booking'),
      ),
    );
  }
}
