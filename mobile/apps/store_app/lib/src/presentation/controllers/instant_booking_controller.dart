import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_models/randev_models.dart';
import 'package:debounce_throttle/debounce_throttle.dart';

/// Controller for instant walk-in booking with autocomplete
class InstantBookingController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  // Form controllers
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final notesController = TextEditingController();

  // Search debouncer
  late final Debouncer<String> _nameDebouncer;
  late final Debouncer<String> _phoneDebouncer;

  // Form state
  final RxString selectedServiceId = ''.obs;
  final RxString selectedStaffId = ''.obs;
  final RxString selectedTimeSlot = ''.obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;

  // Autocomplete data
  final RxList<Map<String, dynamic>> nameSuggestions = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> phoneSuggestions = <Map<String, dynamic>>[].obs;
  final RxBool isSearchingNames = false.obs;
  final RxBool isSearchingPhones = false.obs;

  // Available data
  final RxList<Service> services = <Service>[].obs;
  final RxList<Staff> staffList = <Staff>[].obs;
  final RxList<TimeSlot> availableSlots = <TimeSlot>[].obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isCreating = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _nameDebouncer = Debouncer<String>(
      const Duration(milliseconds: 300),
      initialValue: '',
    );
    _phoneDebouncer = Debouncer<String>(
      const Duration(milliseconds: 300),
      initialValue: '',
    );

    // Listen to debounced search
    _nameDebouncer.values.listen((value) {
      if (value.length >= 2) _searchClientsByName(value);
    });
    _phoneDebouncer.values.listen((value) {
      if (value.length >= 4) _searchClientsByPhone(value);
    });

    _loadServicesAndStaff();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    notesController.dispose();
    super.onClose();
  }

  /// Called on name input change (debounced)
  void onNameChanged(String value) {
    _nameDebouncer.value = value;
  }

  /// Called on phone input change (debounced)
  void onPhoneChanged(String value) {
    _phoneDebouncer.value = value;
  }

  /// Select a client from autocomplete
  void selectClient(Map<String, dynamic> client) {
    nameController.text = '${client['firstName']} ${client['lastName']}';
    phoneController.text = client['phone'] ?? '';
    nameSuggestions.clear();
    phoneSuggestions.clear();
  }

  void selectService(String id) => selectedServiceId.value = id;
  void selectStaff(String id) => selectedStaffId.value = id;
  void selectTimeSlot(String slot) => selectedTimeSlot.value = slot;
  void selectDate(DateTime date) {
    selectedDate.value = date;
    if (selectedStaffId.value.isNotEmpty) {
      _loadAvailableSlots();
    }
  }

  /// Create booking
  Future<bool> createBooking() async {
    if (!_validateForm()) return false;

    isCreating.value = true;
    error.value = '';

    final result = await _apiClient.mutate<Booking>(
      document: r'''
        mutation CreateBooking($input: CreateBookingInput!) {
          createBooking(input: $input) {
            id date startTime endTime status
            client { id firstName lastName }
            service { id name }
          }
        }
      ''',
      variables: {
        'input': {
          'storeId': 'current_store',
          'clientName': nameController.text.trim(),
          'clientPhone': phoneController.text.trim(),
          'serviceId': selectedServiceId.value,
          'staffId': selectedStaffId.value.isEmpty ? null : selectedStaffId.value,
          'date': selectedDate.value.toIso8601String(),
          'startTime': selectedTimeSlot.value,
          'notes': notesController.text.isEmpty ? null : notesController.text,
          'source': 'walkIn',
        },
      },
      parser: (data) => Booking.fromJson(data['createBooking'] as Map<String, dynamic>),
    );

    isCreating.value = false;

    return result.when(
      success: (booking) {
        Get.snackbar('Success', 'Booking created successfully');
        return true;
      },
      failure: (err) {
        error.value = err.message;
        Get.snackbar('Error', err.message);
        return false;
      },
    );
  }

  Future<void> _searchClientsByName(String query) async {
    isSearchingNames.value = true;

    final result = await _apiClient.query<List<Map<String, dynamic>>>(
      document: r'''
        query SearchClients($query: String!) {
          searchClients(query: $query, limit: 5) {
            id firstName lastName phone email lastVisit
          }
        }
      ''',
      variables: {'query': query},
      parser: (data) {
        final clients = data['searchClients'] as List<dynamic>;
        return clients.cast<Map<String, dynamic>>();
      },
    );

    result.when(
      success: (results) => nameSuggestions.value = results,
      failure: (_) => nameSuggestions.clear(),
    );
    isSearchingNames.value = false;
  }

  Future<void> _searchClientsByPhone(String query) async {
    isSearchingPhones.value = true;

    final result = await _apiClient.query<List<Map<String, dynamic>>>(
      document: r'''
        query SearchClientsByPhone($phone: String!) {
          searchClientsByPhone(phone: $phone, limit: 5) {
            id firstName lastName phone email lastVisit
          }
        }
      ''',
      variables: {'phone': query},
      parser: (data) {
        final clients = data['searchClientsByPhone'] as List<dynamic>;
        return clients.cast<Map<String, dynamic>>();
      },
    );

    result.when(
      success: (results) => phoneSuggestions.value = results,
      failure: (_) => phoneSuggestions.clear(),
    );
    isSearchingPhones.value = false;
  }

  Future<void> _loadServicesAndStaff() async {
    final results = await Future.wait([
      _apiClient.query(
        document: r'''
          query GetStoreServices {
            services {
              id name description duration pricing { price }
              isActive
            }
          }
        ''',
        parser: (data) {
          final services = data['services'] as List<dynamic>;
          return services.map((s) => Service.fromJson(s)).toList();
        },
      ),
      _apiClient.query(
        document: r'''
          query GetStoreStaff {
            staff {
              id firstName lastName avatar specialties isActive
            }
          }
        ''',
        parser: (data) {
          final staff = data['staff'] as List<dynamic>;
          return staff.map((s) => Staff.fromJson(s)).toList();
        },
      ),
    ]);

    results[0].when(
      success: (s) => services.value = s as List<Service>,
      failure: (_) {},
    );
    results[1].when(
      success: (s) => staffList.value = s as List<Staff>,
      failure: (_) {},
    );
  }

  Future<void> _loadAvailableSlots() async {
    if (selectedStaffId.value.isEmpty) return;

    final result = await _apiClient.query<List<TimeSlot>>(
      document: r'''
        query GetAvailableSlots($staffId: ID!, $date: Date!) {
          availableSlots(staffId: $staffId, date: $date) {
            id startTime endTime isAvailable
          }
        }
      ''',
      variables: {
        'staffId': selectedStaffId.value,
        'date': selectedDate.value.toIso8601String(),
      },
      parser: (data) {
        final slots = data['availableSlots'] as List<dynamic>;
        return slots.map((s) => TimeSlot(
          id: s['id'],
          startTime: s['startTime'],
          endTime: s['endTime'],
          isAvailable: s['isAvailable'],
        )).toList();
      },
    );

    result.when(
      success: (slots) => availableSlots.value = slots,
      failure: (_) => availableSlots.clear(),
    );
  }

  bool _validateForm() {
    if (nameController.text.trim().isEmpty) {
      error.value = 'Please enter client name';
      return false;
    }
    if (phoneController.text.trim().isEmpty) {
      error.value = 'Please enter phone number';
      return false;
    }
    if (selectedServiceId.value.isEmpty) {
      error.value = 'Please select a service';
      return false;
    }
    if (selectedTimeSlot.value.isEmpty) {
      error.value = 'Please select a time slot';
      return false;
    }
    return true;
  }
}
