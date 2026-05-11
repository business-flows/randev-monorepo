import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:fl_chart/fl_chart.dart';

/// Controller for store analytics and statistics
class StatsController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  // Summary stats
  final RxInt todayBookings = 0.obs;
  final RxInt weekBookings = 0.obs;
  final RxInt monthBookings = 0.obs;
  final RxDouble todayRevenue = 0.0.obs;
  final RxDouble weekRevenue = 0.0.obs;
  final RxDouble monthRevenue = 0.0.obs;
  final RxDouble occupancyRate = 0.0.obs;

  // Chart data
  final RxList<FlSpot> weeklyRevenueSpots = <FlSpot>[].obs;
  final RxList<StaffPerformance> staffPerformance = <StaffPerformance>[].obs;

  // Loading
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  Future<void> loadStats() async {
    isLoading.value = true;
    error.value = '';

    final result = await _apiClient.query<Map<String, dynamic>>(
      document: r'''
        query GetStoreStats {
          storeStats {
            today { bookings revenue }
            week { bookings revenue dailyRevenue }
            month { bookings revenue }
            occupancyRate
            staffPerformance {
              staffId staffName bookingsCompleted revenue
            }
          }
        }
      ''',
      parser: (data) => data['storeStats'] as Map<String, dynamic>,
    );

    result.when(
      success: (stats) {
        final today = stats['today'] as Map<String, dynamic>;
        final week = stats['week'] as Map<String, dynamic>;
        final month = stats['month'] as Map<String, dynamic>;

        todayBookings.value = today['bookings'] as int? ?? 0;
        todayRevenue.value = (today['revenue'] as num?)?.toDouble() ?? 0.0;
        weekBookings.value = week['bookings'] as int? ?? 0;
        weekRevenue.value = (week['revenue'] as num?)?.toDouble() ?? 0.0;
        monthBookings.value = month['bookings'] as int? ?? 0;
        monthRevenue.value = (month['revenue'] as num?)?.toDouble() ?? 0.0;
        occupancyRate.value = (stats['occupancyRate'] as num?)?.toDouble() ?? 0.0;

        // Parse chart data
        final dailyRevenue = week['dailyRevenue'] as List<dynamic>?;
        if (dailyRevenue != null) {
          weeklyRevenueSpots.value = dailyRevenue
              .asMap()
              .entries
              .map((e) => FlSpot(e.key.toDouble(), (e.value as num).toDouble()))
              .toList();
        }

        // Parse staff performance
        final perf = stats['staffPerformance'] as List<dynamic>?;
        if (perf != null) {
          staffPerformance.value = perf
              .map((p) => StaffPerformance.fromJson(p as Map<String, dynamic>))
              .toList();
        }

        isLoading.value = false;
      },
      failure: (err) {
        error.value = err.message;
        isLoading.value = false;
      },
    );
  }

  Future<void> refresh() async => loadStats();
}

class StaffPerformance {
  final String staffId;
  final String staffName;
  final int bookingsCompleted;
  final double revenue;

  StaffPerformance({
    required this.staffId,
    required this.staffName,
    required this.bookingsCompleted,
    required this.revenue,
  });

  factory StaffPerformance.fromJson(Map<String, dynamic> json) {
    return StaffPerformance(
      staffId: json['staffId'] as String,
      staffName: json['staffName'] as String,
      bookingsCompleted: json['bookingsCompleted'] as int? ?? 0,
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
