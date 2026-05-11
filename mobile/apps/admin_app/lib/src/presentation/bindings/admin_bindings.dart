import 'package:get/get.dart';
import '../controllers/controllers.dart';

// ─── Auth Binding ───────────────────────────────────────────────────

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminAuthController>(() => AdminAuthController());
  }
}

// ─── Dashboard Binding ──────────────────────────────────────────────

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminDashboardController>(() => AdminDashboardController());
  }
}

// ─── Business Moderation Binding ────────────────────────────────────

class BusinessModerationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BusinessModerationController>(() => BusinessModerationController());
  }
}

// ─── User Management Binding ────────────────────────────────────────

class UserManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserManagementController>(() => UserManagementController());
  }
}
