import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import '../routes/app_pages.dart';

/// Admin authentication controller
class AdminAuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> login() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      error.value = 'Please fill in all fields';
      return;
    }

    isLoading.value = true;
    error.value = '';

    final success = await _authService.loginWithEmail(
      emailController.text.trim(),
      passwordController.text,
    );

    isLoading.value = false;

    if (success) {
      final role = _authService.currentUser.value?.role;
      if (role == UserRole.superAdmin || role == UserRole.admin) {
        Get.offAllNamed(Routes.dashboard);
      } else {
        error.value = 'You do not have admin privileges';
        await _authService.logout();
      }
    } else {
      error.value = 'Invalid credentials';
    }
  }
}
