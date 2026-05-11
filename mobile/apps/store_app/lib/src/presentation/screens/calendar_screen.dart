import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:intl/intl.dart';
import '../controllers/calendar_controller.dart';
import 'widgets/store_nav_scaffold.dart';

/// Calendar screen - weekly view of all bookings with color coding
class CalendarScreen extends GetView<CalendarController> {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreNavScaffold(
      currentIndex: 0,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            const Divider(),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const SkeletonList(itemCount: 5, itemHeight: 80);
                }

                if (controller.error.value.isNotEmpty) {
                  return ErrorView.network(
                    message: controller.error.value,
                    onRetry: controller.refresh,
                  );
                }

                return CalendarWidget(
                  selectedDate: controller.selectedDate.value,
                  view: controller.currentView.value,
                  onDateSelected: controller.onDateSelected,
                  onWeekChanged: controller.onWeekChanged,
                  events: controller.calendarEvents,
                  staffColumns: controller.currentView.value == CalendarView.day
                      ? controller.staffNames
                      : null,
                  eventBuilder: (event) => _buildBookingEvent(event),
                  onSlotLongPress: () => Get.toNamed('/instant-booking'),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            'Calendar',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const Spacer(),
          Obx(() => TextButton.icon(
                onPressed: controller.toggleView,
                icon: Icon(
                  controller.currentView.value == CalendarView.week
                      ? Icons.view_day
                      : Icons.view_week,
                  size: 18,
                ),
                label: Text(
                  controller.currentView.value == CalendarView.week
                      ? 'Day View'
                      : 'Week View',
                ),
              )),
          IconButton(
            onPressed: controller.goToToday,
            icon: const Icon(Icons.today),
            tooltip: 'Today',
          ),
        ],
      ),
    );
  }

  Widget _buildBookingEvent(CalendarEvent event) {
    final data = event.data ?? {};
    final bookingId = data['bookingId'] as String?;

    return GestureDetector(
      onTap: bookingId != null
          ? () => Get.toNamed('/booking/$bookingId')
          : null,
      child: Container(
        margin: const EdgeInsets.only(left: 52, bottom: 6, right: 16),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: (event.color ?? Colors.blue).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: (event.color ?? Colors.blue).withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 6,
              height: 36,
              decoration: BoxDecoration(
                color: event.color ?? Colors.blue,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (event.subtitle != null)
                    Text(
                      event.subtitle!,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              '${event.startTime}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
