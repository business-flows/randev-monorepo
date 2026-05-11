import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_models/randev_models.dart';

/// Controller for business moderation - approve, suspend, reviews
class BusinessModerationController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  final RxList<Business> businesses = <Business>[].obs;
  final RxList<Review> pendingReviews = <Review>[].obs;
  final RxList<Map<String, dynamic>> reports = <Map<String, dynamic>>[].obs;

  // Filters
  final RxString statusFilter = ''.obs;

  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadBusinesses();
    loadPendingReviews();
  }

  Future<void> loadBusinesses() async {
    isLoading.value = true;

    final result = await _apiClient.query(
      document: r'''
        query GetBusinesses($status: BusinessStatus) {
          businesses(status: $status) {
            id name description logo status createdAt
            stores { id name status }
          }
        }
      ''',
      variables: statusFilter.value.isNotEmpty
          ? {'status': statusFilter.value}
          : {},
      parser: (data) {
        final businesses = data['businesses'] as List<dynamic>;
        return businesses.map((b) => Business.fromJson(b)).toList();
      },
    );

    result.when(
      success: (list) {
        businesses.value = list as List<Business>;
        isLoading.value = false;
      },
      failure: (err) {
        error.value = err.message;
        isLoading.value = false;
      },
    );
  }

  Future<void> approveBusiness(String id) async {
    final result = await _apiClient.mutate(
      document: r'''
        mutation ApproveBusiness($id: ID!) {
          approveBusiness(id: $id) { id status }
        }
      ''',
      variables: {'id': id},
      parser: (data) => data['approveBusiness'],
    );

    result.when(
      success: (_) {
        Get.snackbar('Success', 'Business approved');
        loadBusinesses();
      },
      failure: (err) => Get.snackbar('Error', err.message),
    );
  }

  Future<void> suspendBusiness(String id) async {
    final result = await _apiClient.mutate(
      document: r'''
        mutation SuspendBusiness($id: ID!) {
          suspendBusiness(id: $id) { id status }
        }
      ''',
      variables: {'id': id},
      parser: (data) => data['suspendBusiness'],
    );

    result.when(
      success: (_) {
        Get.snackbar('Success', 'Business suspended');
        loadBusinesses();
      },
      failure: (err) => Get.snackbar('Error', err.message),
    );
  }

  Future<void> loadPendingReviews() async {
    final result = await _apiClient.query(
      document: r'''
        query GetPendingReviews {
          pendingReviews {
            id storeId rating comment user { firstName lastName }
            createdAt
          }
        }
      ''',
      parser: (data) {
        final reviews = data['pendingReviews'] as List<dynamic>;
        return reviews.map((r) => Review.fromJson(r)).toList();
      },
    );

    result.when(
      success: (list) => pendingReviews.value = list as List<Review>,
      failure: (_) {},
    );
  }

  Future<void> moderateReview(String id, {required bool approve}) async {
    final result = await _apiClient.mutate(
      document: r'''
        mutation ModerateReview($id: ID!, $approve: Boolean!) {
          moderateReview(id: $id, approve: $approve)
        }
      ''',
      variables: {'id': id, 'approve': approve},
      parser: (data) => data['moderateReview'],
    );

    result.when(
      success: (_) {
        Get.snackbar('Success', approve ? 'Review approved' : 'Review rejected');
        loadPendingReviews();
      },
      failure: (err) => Get.snackbar('Error', err.message),
    );
  }

  void setStatusFilter(String? status) {
    statusFilter.value = status ?? '';
    loadBusinesses();
  }

  Future<void> refresh() async {
    await loadBusinesses();
    await loadPendingReviews();
  }
}
