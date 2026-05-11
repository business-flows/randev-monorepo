import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import '../controllers/availability_controller.dart';

/// Working hours and availability management
class AvailabilityScreen extends GetView<AvailabilityController> {
  const AvailabilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Schedule', style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: controller.isSaving.value ? null : controller.saveSchedule,
            child: Obx(() => controller.isSaving.value
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text('Save', style: GoogleFonts.poppins(fontWeight: FontWeight.w600))),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const SkeletonList(itemCount: 7, itemHeight: 80);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.weeklySchedule.length,
          itemBuilder: (context, index) => _buildDayCard(index),
        );
      }),
    );
  }

  Widget _buildDayCard(int index) {
    final day = controller.weeklySchedule[index];
    final dayName = day.day.name[0].toUpperCase() + day.day.name.substring(1);

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Switch(
                value: day.isOpen,
                onChanged: (_) => controller.toggleDayOpen(index),
              ),
              const SizedBox(width: 8),
              Text(
                dayName,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: day.isOpen ? Colors.black87 : Colors.grey.shade400,
                ),
              ),
              const Spacer(),
              if (day.isOpen)
                TextButton.icon(
                  onPressed: () => controller.addSlot(index),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text('Add', style: GoogleFonts.poppins(fontSize: 12)),
                ),
            ],
          ),
          if (day.isOpen) ...[
            const SizedBox(height: 8),
            ...day.slots.asMap().entries.map((entry) {
              final slotIndex = entry.key;
              final slot = entry.value;
              return _buildTimeSlot(index, slotIndex, slot);
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeSlot(int dayIndex, int slotIndex, TimeRange slot) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: _buildTimeButton(
              label: slot.start,
              onTap: () => _showTimePicker(dayIndex, slotIndex, isStart: true),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('to', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600)),
          ),
          Expanded(
            child: _buildTimeButton(
              label: slot.end,
              onTap: () => _showTimePicker(dayIndex, slotIndex, isStart: false),
            ),
          ),
          if (controller.weeklySchedule[dayIndex].slots.length > 1)
            IconButton(
              icon: Icon(Icons.delete_outline, size: 18, color: Colors.red.shade400),
              onPressed: () => controller.removeSlot(dayIndex, slotIndex),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeButton({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Future<void> _showTimePicker(int dayIndex, int slotIndex, {required bool isStart}) async {
    final time = await showTimePicker(
      context: Get.context!,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      final formatted = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      controller.updateSlot(
        dayIndex,
        slotIndex,
        start: isStart ? formatted : null,
        end: isStart ? null : formatted,
      );
    }
  }
}
