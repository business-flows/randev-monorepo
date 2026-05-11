import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_models/randev_models.dart';

/// Controller for user management
class UserManagementController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  final RxList<User> users = <User>[].obs;
  final RxString roleFilter = ''.obs;
  final RxString searchQuery = ''.obs;

  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadUsers();
  }

  Future<void> loadUsers() async {
    isLoading.value = true;
    error.value = '';

    final result = await _apiClient.query(
      document: r'''
        query GetUsers($role: UserRole, $search: String) {
          users(role: $role, search: $search, limit: 100) {
            id email firstName lastName avatar role isActive
            createdAt lastLoginAt
          }
        }
      ''',
      variables: {
        if (roleFilter.value.isNotEmpty) 'role': roleFilter.value,
        if (searchQuery.value.isNotEmpty) 'search': searchQuery.value,
      },
      parser: (data) {
        final users = data['users'] as List<dynamic>;
        return users.map((u) => User.fromJson(u)).toList();
      },
    );

    result.when(
      success: (list) {
        users.value = list as List<User>;
        isLoading.value = false;
      },
      failure: (err) {
        error.value = err.message;
        isLoading.value = false;
      },
    );
  }

  Future<void> toggleUserActive(String id, bool isActive) async {
    final result = await _apiClient.mutate(
      document: r'''
        mutation UpdateUserStatus($id: ID!, $isActive: Boolean!) {
          updateUserStatus(id: $id, isActive: $isActive) { id isActive }
        }
      ''',
      variables: {'id': id, 'isActive': isActive},
      parser: (data) => data['updateUserStatus'],
    );

    result.when(
      success: (_) {
        Get.snackbar('Success', 'User status updated');
        loadUsers();
      },
      failure: (err) => Get.snackbar('Error', err.message),
    );
  }

  void setRoleFilter(String? role) {
    roleFilter.value = role ?? '';
    loadUsers();
  }

  void search(String query) {
    searchQuery.value = query;
    loadUsers();
  }

  Future<void> refresh() async => loadUsers();
}
