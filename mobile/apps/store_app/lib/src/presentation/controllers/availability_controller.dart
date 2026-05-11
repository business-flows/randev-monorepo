import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_models/randev_models.dart';

/// Controller for managing working hours, breaks, and holidays
class AvailabilityController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  final RxList<DaySchedule> weeklySchedule = <DaySchedule>[].obs;
  final RxList<Holiday> holidays = <Holiday>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeDefaultSchedule();
    loadAvailability();
  }

  void _initializeDefaultSchedule() {
    weeklySchedule.value = List.generate(7, (index) {
      return DaySchedule(
        day: DayOfWeek.values[index],
        isOpen: index < 5,
        slots: index < 5
            ? [const TimeRange(start: '09:00', end: '18:00')]
            : [],
      );
    });
  }

  Future<void> loadAvailability() async {
    isLoading.value = true;

    final result = await _apiClient.query<Map<String, dynamic>>(
      document: r'''
        query GetAvailability {
          myAvailability {
            schedule { day isOpen slots { start end } }
            holidays {
              id startDate endDate reason status requestedBy
            }
          }
        }
      ''',
      parser: (data) => data['myAvailability'] as Map<String, dynamic>,
    );

    result.when(
      success: (data) {
        if (data['schedule'] != null) {
          final schedule = (data['schedule'] as List)
              .map((s) => DaySchedule.fromJson(s as Map<String, dynamic>))
              .toList();
          weeklySchedule.value = schedule;
        }
        if (data['holidays'] != null) {
          final h = (data['holidays'] as List)
              .map((h) => Holiday.fromJson(h as Map<String, dynamic>))
              .toList();
          holidays.value = h;
        }
        isLoading.value = false;
      },
      failure: (err) {
        error.value = err.message;
        isLoading.value = false;
      },
    );
  }

  void toggleDayOpen(int index) {
    final current = weeklySchedule[index];
    weeklySchedule[index] = DaySchedule(
      day: current.day,
      isOpen: !current.isOpen,
      slots: current.isOpen ? [] : [const TimeRange(start: '09:00', end: '18:00')],
    );
  }

  void updateSlot(int dayIndex, int slotIndex, {String? start, String? end}) {
    final day = weeklySchedule[dayIndex];
    final updatedSlots = List<TimeRange>.from(day.slots);
    final current = updatedSlots[slotIndex];
    updatedSlots[slotIndex] = TimeRange(
      start: start ?? current.start,
      end: end ?? current.end,
    );
    weeklySchedule[dayIndex] = DaySchedule(
      day: day.day,
      isOpen: day.isOpen,
      slots: updatedSlots,
    );
  }

  void addSlot(int dayIndex) {
    final day = weeklySchedule[dayIndex];
    final updatedSlots = List<TimeRange>.from(day.slots);
    updatedSlots.add(const TimeRange(start: '09:00', end: '18:00'));
    weeklySchedule[dayIndex] = DaySchedule(
      day: day.day,
      isOpen: day.isOpen,
      slots: updatedSlots,
    );
  }

  void removeSlot(int dayIndex, int slotIndex) {
    final day = weeklySchedule[dayIndex];
    final updatedSlots = List<TimeRange>.from(day.slots);
    if (updatedSlots.length > 1) {
      updatedSlots.removeAt(slotIndex);
      weeklySchedule[dayIndex] = DaySchedule(
        day: day.day,
        isOpen: day.isOpen,
        slots: updatedSlots,
      );
    }
  }

  Future<bool> saveSchedule() async {
    isSaving.value = true;

    final result = await _apiClient.mutate(
      document: r'''
        mutation UpdateAvailability($schedule: [DayScheduleInput!]!) {
          updateAvailability(schedule: $schedule) {
            schedule { day isOpen slots { start end } }
          }
        }
      ''',
      variables: {
        'schedule': weeklySchedule.map((s) => {
          'day': s.day.name,
          'isOpen': s.isOpen,
          'slots': s.slots.map((t) => {'start': t.start, 'end': t.end}).toList(),
        }).toList(),
      },
      parser: (data) => data['updateAvailability'],
    );

    isSaving.value = false;

    return result.when(
      success: (_) {
        Get.snackbar('Success', 'Schedule saved');
        return true;
      },
      failure: (err) {
        Get.snackbar('Error', err.message);
        return false;
      },
    );
  }

  Future<bool> requestHoliday({
    required DateTime startDate,
    required DateTime endDate,
    String? reason,
  }) async {
    isSaving.value = true;

    final result = await _apiClient.mutate(
      document: r'''
        mutation RequestHoliday($input: HolidayRequestInput!) {
          requestHoliday(input: $input) {
            id startDate endDate reason status
          }
        }
      ''',
      variables: {
        'input': {
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
          'reason': reason,
        },
      },
      parser: (data) => data['requestHoliday'],
    );

    isSaving.value = false;

    return result.when(
      success: (holiday) {
        Get.snackbar('Success', 'Holiday request submitted');
        loadAvailability();
        return true;
      },
      failure: (err) {
        Get.snackbar('Error', err.message);
        return false;
      },
    );
  }
}
