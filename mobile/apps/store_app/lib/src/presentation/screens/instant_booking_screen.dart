import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import 'package:intl/intl.dart';
import '../controllers/instant_booking_controller.dart';
import 'widgets/store_nav_scaffold.dart';

/// Instant walk-in booking screen with autocomplete
class InstantBookingScreen extends GetView<InstantBookingController> {
  const InstantBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreNavScaffold(
      currentIndex: 2,
      body: Scaffold(
        appBar: AppBar(
          title: Text('New Booking', style: GoogleFonts.poppins()),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSection('Client Information', [
                _buildNameInput(context),
                const SizedBox(height: 16),
                _buildPhoneInput(context),
              ]),
              const SizedBox(height: 24),
              _buildSection('Service', [
                _buildServiceSelector(context),
              ]),
              const SizedBox(height: 24),
              _buildSection('Staff (Optional)', [
                _buildStaffSelector(context),
              ]),
              const SizedBox(height: 24),
              _buildSection('Date & Time', [
                _buildDatePicker(context),
                const SizedBox(height: 12),
                _buildTimeSlotPicker(context),
              ]),
              const SizedBox(height: 24),
              _buildSection('Notes', [
                AppInput(
                  hint: 'Add any special notes...',
                  controller: controller.notesController,
                  maxLines: 3,
                ),
              ]),
              const SizedBox(height: 32),
              Obx(() => AppButton.filled(
                    label: 'Create Booking',
                    onPressed: controller.isCreating.value
                        ? null
                        : () async {
                            final success = await controller.createBooking();
                            if (success) {
                              Get.back();
                            }
                          },
                    isLoading: controller.isCreating.value,
                    isFullWidth: true,
                    size: AppButtonSize.large,
                  )),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildNameInput(BuildContext context) {
    return Obx(() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppInput(
              label: 'Client Name',
              hint: 'Start typing to search...',
              controller: controller.nameController,
              onChanged: controller.onNameChanged,
              prefixIcon: const Icon(Icons.person_outline),
              suffixIcon: controller.isSearchingNames.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : null,
            ),
            if (controller.nameSuggestions.isNotEmpty)
              _buildSuggestionsList(
                controller.nameSuggestions,
                onSelect: controller.selectClient,
              ),
          ],
        ));
  }

  Widget _buildPhoneInput(BuildContext context) {
    return Obx(() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppInput.phone(
              controller: controller.phoneController,
              onChanged: controller.onPhoneChanged,
              hint: 'Phone number',
            ),
            if (controller.phoneSuggestions.isNotEmpty)
              _buildSuggestionsList(
                controller.phoneSuggestions,
                onSelect: controller.selectClient,
              ),
          ],
        ));
  }

  Widget _buildSuggestionsList(
    List<Map<String, dynamic>> suggestions, {
    required Function(Map<String, dynamic>) onSelect,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      constraints: const BoxConstraints(maxHeight: 200),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final client = suggestions[index];
          return ListTile(
            dense: true,
            leading: StaffAvatar(
              name: '${client['firstName']} ${client['lastName']}',
              size: 36,
            ),
            title: Text(
              '${client['firstName']} ${client['lastName']}',
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            subtitle: client['phone'] != null
                ? Text(
                    client['phone'] as String,
                    style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600),
                  )
                : null,
            trailing: client['lastVisit'] != null
                ? Text(
                    'Visited',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.green.shade600,
                    ),
                  )
                : null,
            onTap: () => onSelect(client),
          );
        },
      ),
    );
  }

  Widget _buildServiceSelector(BuildContext context) {
    return Obx(() => controller.services.isEmpty
        ? _buildEmptyPlaceholder('No services available')
        : Column(
            children: controller.services.where((s) => s.isActive).map((service) {
              final isSelected = controller.selectedServiceId.value == service.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ServiceTile(
                  name: service.name,
                  description: service.description,
                  duration: service.duration,
                  prices: service.pricing.map((p) => p.price).toList(),
                  isSelected: isSelected,
                  onTap: () => controller.selectService(service.id),
                ),
              );
            }).toList(),
          ));
  }

  Widget _buildStaffSelector(BuildContext context) {
    return Obx(() => controller.staffList.isEmpty
        ? _buildEmptyPlaceholder('No staff available')
        : Column(
            children: controller.staffList.where((s) => s.isActive).map((staff) {
              final isSelected = controller.selectedStaffId.value == staff.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: StaffListItem(
                  imageUrl: staff.avatar,
                  name: staff.fullName,
                  jobTitle: staff.jobTitle,
                  specialties: staff.specialties,
                  isSelected: isSelected,
                  onTap: () => controller.selectStaff(staff.id),
                ),
              );
            }).toList(),
          ));
  }

  Widget _buildDatePicker(BuildContext context) {
    return Obx(() => AppCard.outlined(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(Icons.calendar_today,
                  size: 20, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  DateFormat('EEEE, MMM d, yyyy')
                      .format(controller.selectedDate.value),
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: controller.selectedDate.value,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                  );
                  if (date != null) controller.selectDate(date);
                },
                child: Text('Change', style: GoogleFonts.poppins(fontSize: 12)),
              ),
            ],
          ),
        ));
  }

  Widget _buildTimeSlotPicker(BuildContext context) {
    return Obx(() {
      final slots = controller.availableSlots;
      if (slots.isEmpty && controller.selectedStaffId.value.isNotEmpty) {
        return _buildEmptyPlaceholder('No available slots for selected date');
      }
      if (controller.selectedStaffId.value.isEmpty) {
        return _buildEmptyPlaceholder('Select a staff member first');
      }

      final selectedSlot = slots.firstWhereOrNull(
        (s) => s.startTime == controller.selectedTimeSlot.value,
      );

      return TimeSlotGrid(
        slots: slots.map((s) => ui.TimeSlot(
          id: s.id,
          startTime: s.startTime,
          endTime: s.endTime,
          isAvailable: s.isAvailable,
        )).toList(),
        selectedSlot: selectedSlot != null
            ? ui.TimeSlot(
                id: selectedSlot.id,
                startTime: selectedSlot.startTime,
                endTime: selectedSlot.endTime,
                isAvailable: selectedSlot.isAvailable,
              )
            : null,
        onSlotSelected: (slot) => controller.selectTimeSlot(slot.startTime),
        crossAxisCount: 3,
      );
    });
  }

  Widget _buildEmptyPlaceholder(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 18, color: Colors.grey.shade400),
          const SizedBox(width: 8),
          Text(
            message,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
