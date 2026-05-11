import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import '../routes/app_pages.dart';

/// Controller for staff login (email/phone + OTP)
class LoginController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // Form controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  // State
  final RxBool isLoading = false.obs;
  final RxBool isOtpSent = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool usePhoneLogin = false.obs;
  final RxString errorMessage = ''.obs;

  // Countdown timer for OTP resend
  final RxInt otpCountdown = 60.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    otpController.dispose();
    super.onClose();
  }

  /// Toggle between email and phone login
  void toggleLoginMethod() {
    usePhoneLogin.value = !usePhoneLogin.value;
    errorMessage.value = '';
  }

  /// Login with email + password
  Future<void> loginWithEmail() async {
    if (!_validateEmailForm()) return;

    isLoading.value = true;
    errorMessage.value = '';

    final success = await _authService.loginWithEmail(
      emailController.text.trim(),
      passwordController.text,
    );

    isLoading.value = false;

    if (success) {
      Get.offAllNamed(Routes.calendar);
    } else {
      errorMessage.value = 'Invalid email or password';
    }
  }

  /// Request OTP for phone login
  Future<void> requestOtp() async {
    if (phoneController.text.length < 8) {
      errorMessage.value = 'Please enter a valid phone number';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    final success = await _authService.requestOtp(phoneController.text.trim());

    isLoading.value = false;

    if (success) {
      isOtpSent.value = true;
      _startOtpCountdown();
    } else {
      errorMessage.value = 'Failed to send OTP. Please try again.';
    }
  }

  /// Login with phone + OTP
  Future<void> loginWithPhone() async {
    if (otpController.text.length < 4) {
      errorMessage.value = 'Please enter the OTP code';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    final success = await _authService.loginWithPhone(
      phoneController.text.trim(),
      otpController.text.trim(),
    );

    isLoading.value = false;

    if (success) {
      Get.offAllNamed(Routes.calendar);
    } else {
      errorMessage.value = 'Invalid OTP. Please try again.';
    }
  }

  void _startOtpCountdown() {
    otpCountdown.value = 60;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      otpCountdown.value--;
      return otpCountdown.value > 0;
    });
  }

  bool _validateEmailForm() {
    if (emailController.text.isEmpty || !emailController.text.contains('@')) {
      errorMessage.value = 'Please enter a valid email';
      return false;
    }
    if (passwordController.text.length < 6) {
      errorMessage.value = 'Password must be at least 6 characters';
      return false;
    }
    return true;
  }
}
