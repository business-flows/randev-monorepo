import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:fl_chart/fl_chart.dart';

/// Controller for admin dashboard with platform overview
class AdminDashboardController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  // Summary stats
  final RxInt totalBusinesses = 0.obs;
  final RxInt totalStores = 0.obs;
  final RxInt totalBookings = 0.obs;
  final RxInt totalUsers = 0.obs;
  final RxDouble platformRevenue = 0.0.obs;

  // Chart data
  final RxList<FlSpot> revenueSpots = <FlSpot>[].obs;
  final RxList<FlSpot> bookingSpots = <FlSpot>[].obs;

  // Recent activity
  final RxList<ActivityItem> recentActivity = <ActivityItem>[].obs;

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;

    final result = await _apiClient.query(
      document: r'''
        query GetPlatformOverview {
          platformOverview {
            totalBusinesses
            totalStores
            totalBookings
            totalUsers
            platformRevenue
            monthlyRevenue {
              month
              revenue
              bookings
            }
            recentActivity {
              id type message timestamp user
            }
          }
        }
      ''',
      parser: (data) => data['platformOverview'] as Map<String, dynamic>,
    );

    result.when(
      success: (data) {
        totalBusinesses.value = data['totalBusinesses'] as int? ?? 0;
        totalStores.value = data['totalStores'] as int? ?? 0;
        totalBookings.value = data['totalBookings'] as int? ?? 0;
        totalUsers.value = data['totalUsers'] as int? ?? 0;
        platformRevenue.value = (data['platformRevenue'] as num?)?.toDouble() ?? 0.0;

        final monthly = data['monthlyRevenue'] as List<dynamic>?;
        if (monthly != null) {
          revenueSpots.value = monthly.asMap().entries.map((e) {
            return FlSpot(e.key.toDouble(), (e.value['revenue'] as num).toDouble());
          }).toList();
          bookingSpots.value = monthly.asMap().entries.map((e) {
            return FlSpot(e.key.toDouble(), (e.value['bookings'] as num).toDouble());
          }).toList();
        }

        final activity = data['recentActivity'] as List<dynamic>?;
        if (activity != null) {
          recentActivity.value = activity
              .map((a) => ActivityItem.fromJson(a as Map<String, dynamic>))
              .toList();
        }

        isLoading.value = false;
      },
      failure: (_) => isLoading.value = false,
    );
  }

  Future<void> refresh() async => loadDashboard();
}

class ActivityItem {
  final String id;
  final String type;
  final String message;
  final DateTime timestamp;
  final String? user;

  ActivityItem({
    required this.id,
    required this.type,
    required this.message,
    required this.timestamp,
    this.user,
  });

  factory ActivityItem.fromJson(Map<String, dynamic> json) {
    return ActivityItem(
      id: json['id'] as String,
      type: json['type'] as String,
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      user: json['user'] as String?,
    );
  }
}
