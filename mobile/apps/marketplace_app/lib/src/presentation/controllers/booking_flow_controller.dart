import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_models/randev_models.dart';
import 'package:randev_ui/randev_ui.dart';

/// Multi-step booking flow controller (service -> staff -> date -> time -> confirm)
class BookingFlowController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  // Flow state
  final RxInt currentStep = 0.obs;
  final List<String> stepLabels = ['Service', 'Staff', 'Date', 'Time', 'Confirm'];

  // Selections
  final Rx<Service?> selectedService = Rx<Service?>(null);
  final Rx<Staff?> selectedStaff = Rx<Staff?>(null);
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final Rx<ui.TimeSlot?> selectedTimeSlot = Rx<ui.TimeSlot?>(null);

  // Available data
  final RxList<Staff> availableStaff = <Staff>[].obs;
  final RxList<ui.TimeSlot> availableSlots = <ui.TimeSlot>[].obs;

  // Loading
  final RxBool isLoading = false.obs;
  final RxBool isCreating = false.obs;
  final RxString error = ''.obs;

  String get storeId => Get.arguments?['storeId'] ?? '';

  void selectService(Service service) {
    selectedService.value = service;
    currentStep.value = 1;
    _loadAvailableStaff();
  }

  void selectStaff(Staff? staff) {
    selectedStaff.value = staff;
    currentStep.value = 2;
  }

  void selectDate(DateTime date) {
    selectedDate.value = date;
    currentStep.value = 3;
    _loadAvailableSlots();
  }

  void selectTimeSlot(ui.TimeSlot slot) {
    selectedTimeSlot.value = slot;
    currentStep.value = 4;
  }

  void goBack() {
    if (currentStep.value > 0) {
      currentStep.value--;
    } else {
      Get.back();
    }
  }

  Future<void> _loadAvailableStaff() async {
    if (selectedService.value == null) return;

    isLoading.value = true;

    final result = await _apiClient.query(
      document: r'''
        query GetAvailableStaff($storeId: ID!, $serviceId: ID!) {
          availableStaff(storeId: $storeId, serviceId: $serviceId) {
            id firstName lastName avatar bio jobTitle specialties rating
          }
        }
      ''',
      variables: {
        'storeId': storeId,
        'serviceId': selectedService.value!.id,
      },
      parser: (data) {
        final staff = data['availableStaff'] as List<dynamic>;
        return staff.map((s) => Staff.fromJson(s)).toList();
      },
    );

    result.when(
      success: (staff) {
        availableStaff.value = staff as List<Staff>;
        isLoading.value = false;
      },
      failure: (_) => isLoading.value = false,
    );
  }

  Future<void> _loadAvailableSlots() async {
    final staffId = selectedStaff.value?.id;

    final result = await _apiClient.query(
      document: r'''
        query GetAvailableSlots($storeId: ID!, $date: Date!, $serviceId: ID!, $staffId: ID) {
          availableSlots(storeId: $storeId, date: $date, serviceId: $serviceId, staffId: $staffId) {
            id startTime endTime isAvailable
          }
        }
      ''',
      variables: {
        'storeId': storeId,
        'date': selectedDate.value.toIso8601String(),
        'serviceId': selectedService.value?.id,
        'staffId': staffId,
      },
      parser: (data) {
        final slots = data['availableSlots'] as List<dynamic>;
        return slots.map((s) => ui.TimeSlot(
          id: s['id'],
          startTime: s['startTime'],
          endTime: s['endTime'],
          isAvailable: s['isAvailable'],
        )).toList();
      },
    );

    result.when(
      success: (slots) => availableSlots.value = slots as List<ui.TimeSlot>,
      failure: (_) => availableSlots.clear(),
    );
  }

  Future<bool> confirmBooking() async {
    if (selectedService.value == null || selectedTimeSlot.value == null) {
      return false;
    }

    isCreating.value = true;

    final result = await _apiClient.mutate(
      document: r'''
        mutation CreateBooking($input: CreateBookingInput!) {
          createBooking(input: $input) {
            id date startTime endTime status
          }
        }
      ''',
      variables: {
        'input': {
          'storeId': storeId,
          'serviceId': selectedService.value!.id,
          'staffId': selectedStaff.value?.id,
          'date': selectedDate.value.toIso8601String(),
          'startTime': selectedTimeSlot.value!.startTime,
        },
      },
      parser: (data) => data['createBooking'],
    );

    isCreating.value = false;

    return result.when(
      success: (_) {
        Get.snackbar('Success', 'Booking confirmed!');
        return true;
      },
      failure: (err) {
        Get.snackbar('Error', err.message);
        return false;
      },
    );
  }

  String get formattedDuration {
    final d = selectedService.value?.duration ?? Duration.zero;
    final hours = d.inHours;
    final mins = d.inMinutes % 60;
    if (hours > 0 && mins > 0) return '${hours}h ${mins}m';
    if (hours > 0) return '${hours}h';
    return '${mins}m';
  }

  String? get estimatedPrice {
    final pricing = selectedService.value?.pricing;
    if (pricing == null || pricing.isEmpty) return null;
    final min = pricing.map((p) => p.price).reduce((a, b) => a < b ? a : b);
    return '\$${min.toStringAsFixed(0)}';
  }
}
