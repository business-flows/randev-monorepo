import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_models/randev_models.dart';

/// Controller for store detail, services, staff, reviews
class StoreController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  final Rx<Store?> store = Rx<Store?>(null);
  final RxList<Service> services = <Service>[].obs;
  final RxList<Staff> staffList = <Staff>[].obs;
  final RxList<Review> reviews = <Review>[].obs;

  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  String? get storeId => Get.parameters['id'];

  Future<void> loadStoreDetail() async {
    if (storeId == null) return;

    isLoading.value = true;
    error.value = '';

    final result = await _apiClient.query(
      document: r'''
        query GetStoreDetail($id: ID!) {
          store(id: $id) {
            id name description address city phone email
            coverImage profileImage rating reviewCount isOpen
            workingHours { schedule { day isOpen slots { start end } } }
          }
          storeServices(storeId: $id) {
            id name description duration pricing { price }
            isActive
          }
          storeStaff(storeId: $id) {
            id firstName lastName avatar bio jobTitle specialties rating
          }
          storeReviews(storeId: $id, limit: 10) {
            id rating comment user { firstName lastName avatar }
            createdAt
          }
        }
      ''',
      variables: {'id': storeId},
      parser: (data) => data,
    );

    result.when(
      success: (data) {
        store.value = Store.fromJson(data['store'] as Map<String, dynamic>);

        final svcs = data['storeServices'] as List<dynamic>;
        services.value = svcs.map((s) => Service.fromJson(s)).toList();

        final staff = data['storeStaff'] as List<dynamic>;
        staffList.value = staff.map((s) => Staff.fromJson(s)).toList();

        final rvws = data['storeReviews'] as List<dynamic>;
        reviews.value = rvws.map((r) => Review.fromJson(r)).toList();

        isLoading.value = false;
      },
      failure: (err) {
        error.value = err.message;
        isLoading.value = false;
      },
    );
  }

  Future<void> refresh() async => loadStoreDetail();
}
