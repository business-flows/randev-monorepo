import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import '../routes/app_pages.dart';

/// Auth controller for client login/register
class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // Login
  final loginEmail = TextEditingController();
  final loginPassword = TextEditingController();

  // Register
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final registerEmail = TextEditingController();
  final registerPassword = TextEditingController();
  final confirmPassword = TextEditingController();
  final phone = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxString error = ''.obs;

  @override
  void onClose() {
    loginEmail.dispose();
    loginPassword.dispose();
    firstName.dispose();
    lastName.dispose();
    registerEmail.dispose();
    registerPassword.dispose();
    confirmPassword.dispose();
    phone.dispose();
    super.onClose();
  }

  Future<void> login() async {
    if (loginEmail.text.isEmpty || loginPassword.text.isEmpty) {
      error.value = 'Please fill in all fields';
      return;
    }

    isLoading.value = true;
    error.value = '';

    final success = await _authService.loginWithEmail(
      loginEmail.text.trim(),
      loginPassword.text,
    );

    isLoading.value = false;

    if (success) {
      Get.offAllNamed(Routes.home);
    } else {
      error.value = 'Invalid email or password';
    }
  }

  Future<void> register() async {
    if (firstName.text.isEmpty ||
        lastName.text.isEmpty ||
        registerEmail.text.isEmpty ||
        registerPassword.text.isEmpty) {
      error.value = 'Please fill in all required fields';
      return;
    }

    if (registerPassword.text != confirmPassword.text) {
      error.value = 'Passwords do not match';
      return;
    }

    isLoading.value = true;
    error.value = '';

    final result = await Get.find<RandevApiClient>().mutate(
      document: r'''
        mutation Register($input: RegisterInput!) {
          register(input: $input) {
            accessToken
            refreshToken
            user { id email firstName lastName }
          }
        }
      ''',
      variables: {
        'input': {
          'firstName': firstName.text.trim(),
          'lastName': lastName.text.trim(),
          'email': registerEmail.text.trim(),
          'password': registerPassword.text,
          'phone': phone.text.isEmpty ? null : phone.text.trim(),
        },
      },
      parser: (data) => data['register'],
    );

    isLoading.value = false;

    result.when(
      success: (authData) {
        final tokens = authData as Map<String, dynamic>;
        _authService.setTokens(
          tokens['accessToken'] as String,
          tokens['refreshToken'] as String,
        );
        Get.offAllNamed(Routes.home);
      },
      failure: (err) {
        error.value = err.message;
      },
    );
  }

  Future<void> logout() async {
    await _authService.logout();
    Get.offAllNamed(Routes.login);
  }
}
