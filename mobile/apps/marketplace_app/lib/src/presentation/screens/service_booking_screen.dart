import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import '../controllers/booking_flow_controller.dart';
import '../routes/app_pages.dart';

/// Multi-step booking flow: Service -> Staff -> Date -> Time -> Confirm
class ServiceBookingScreen extends GetView<BookingFlowController> {
  const ServiceBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(
              controller.stepLabels[controller.currentStep.value],
              style: GoogleFonts.poppins(),
            )),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: controller.goBack,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Obx(() => LinearProgressIndicator(
                value: (controller.currentStep.value + 1) / controller.stepLabels.length,
                backgroundColor: Colors.grey.shade200,
              )),
        ),
      ),
      body: Obx(() {
        switch (controller.currentStep.value) {
          case 0:
            return _buildServiceStep();
          case 1:
            return _buildStaffStep();
          case 2:
            return _buildDateStep(context);
          case 3:
            return _buildTimeStep();
          case 4:
            return _buildConfirmStep();
          default:
            return const SizedBox.shrink();
        }
      }),
    );
  }

  // ─── Step 1: Service Selection ──────────────────────────────────────

  Widget _buildServiceStep() {
    final storeController = Get.find<StoreController>();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: storeController.services.length,
      itemBuilder: (context, index) {
        final service = storeController.services[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ServiceTile(
            name: service.name,
            description: service.description,
            duration: service.duration,
            prices: service.pricing.map((p) => p.price).toList(),
            isSelected: controller.selectedService.value?.id == service.id,
            onTap: () => controller.selectService(service),
          ),
        );
      },
    );
  }

  // ─── Step 2: Staff Selection ────────────────────────────────────────

  Widget _buildStaffStep() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: LoadingIndicator(message: 'Loading staff...'));
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard.outlined(
            onTap: () => controller.selectStaff(null),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.people, color: Colors.grey.shade500),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Any Available Staff',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'We\'ll assign the best available staff',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Or choose a specific staff member:',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 12),
          ...controller.availableStaff.map((staff) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: StaffListItem(
                  imageUrl: staff.avatar,
                  name: staff.fullName,
                  jobTitle: staff.jobTitle,
                  specialties: staff.specialties,
                  rating: staff.rating,
                  isSelected: controller.selectedStaff.value?.id == staff.id,
                  onTap: () => controller.selectStaff(staff),
                ),
              )),
        ],
      );
    });
  }

  // ─── Step 3: Date Selection ─────────────────────────────────────────

  Widget _buildDateStep(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Select a date for your appointment',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.8,
            ),
            itemCount: 30,
            itemBuilder: (context, index) {
              final date = DateTime.now().add(Duration(days: index));
              final isSelected = date.year == controller.selectedDate.value.year &&
                  date.month == controller.selectedDate.value.month &&
                  date.day == controller.selectedDate.value.day;
              final isToday = index == 0;

              return GestureDetector(
                onTap: () => controller.selectDate(date),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : isToday
                            ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                            : null,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1],
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: isSelected
                              ? Colors.white70
                              : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── Step 4: Time Selection ─────────────────────────────────────────

  Widget _buildTimeStep() {
    return Obx(() {
      if (controller.availableSlots.isEmpty) {
        return ErrorView.empty(
          title: 'No slots available',
          message: 'Try selecting a different date or staff member.',
          onRefresh: () => controller._loadAvailableSlots(),
        );
      }

      return Padding(
        padding: const EdgeInsets.all(16),
        child: TimeSlotGrid(
          title: DateFormat('EEEE, MMM d').format(controller.selectedDate.value),
          slots: controller.availableSlots,
          selectedSlot: controller.selectedTimeSlot.value,
          onSlotSelected: controller.selectTimeSlot,
        ),
      );
    });
  }

  // ─── Step 5: Confirm ────────────────────────────────────────────────

  Widget _buildConfirmStep() {
    final service = controller.selectedService.value;
    final staff = controller.selectedStaff.value;
    final date = controller.selectedDate.value;
    final timeSlot = controller.selectedTimeSlot.value;

    if (service == null || timeSlot == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Summary',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          _buildSummaryItem(
            icon: Icons.spa,
            label: 'Service',
            value: service.name,
            subValue: controller.formattedDuration,
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            icon: Icons.person,
            label: 'Staff',
            value: staff?.fullName ?? 'Any Available',
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            icon: Icons.calendar_today,
            label: 'Date',
            value: DateFormat('EEEE, MMMM d, yyyy').format(date),
          ),
          const SizedBox(height: 16),
          _buildSummaryItem(
            icon: Icons.access_time,
            label: 'Time',
            value: timeSlot.startTime,
          ),
          if (controller.estimatedPrice != null) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Estimated Price',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  controller.estimatedPrice!,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(Get.context!).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 32),
          AppButton.filled(
            label: 'Confirm Booking',
            onPressed: controller.isCreating.value
                ? null
                : () async {
                    final success = await controller.confirmBooking();
                    if (success) {
                      Get.offAllNamed(Routes.home);
                    }
                  },
            isLoading: controller.isCreating.value,
            isFullWidth: true,
            size: AppButtonSize.large,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String label,
    required String value,
    String? subValue,
  }) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Theme.of(Get.context!).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon,
              color: Theme.of(Get.context!).colorScheme.primary),
        ),
        const SizedBox(width: 16),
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
                value,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subValue != null)
                Text(
                  subValue,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
