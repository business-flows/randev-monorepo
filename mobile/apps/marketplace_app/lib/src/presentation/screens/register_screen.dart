import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import '../controllers/auth_controller.dart';
import '../routes/app_pages.dart';

/// Client registration screen
class RegisterScreen extends GetView<AuthController> {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create Account',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Start booking appointments today',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: AppInput(
                      label: 'First Name',
                      hint: 'John',
                      controller: controller.firstName,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppInput(
                      label: 'Last Name',
                      hint: 'Doe',
                      controller: controller.lastName,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppInput(
                label: 'Email',
                hint: 'you@example.com',
                controller: controller.registerEmail,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
              const SizedBox(height: 16),
              AppInput.phone(
                controller: controller.phone,
              ),
              const SizedBox(height: 16),
              AppInput(
                label: 'Password',
                hint: 'Min 8 characters',
                controller: controller.registerPassword,
                obscureText: true,
                prefixIcon: const Icon(Icons.lock_outlined),
              ),
              const SizedBox(height: 16),
              AppInput(
                label: 'Confirm Password',
                hint: 'Repeat password',
                controller: controller.confirmPassword,
                obscureText: true,
                prefixIcon: const Icon(Icons.lock_outlined),
              ),
              const SizedBox(height: 24),
              Obx(() => AppButton.filled(
                    label: 'Create Account',
                    onPressed: controller.isLoading.value ? null : controller.register,
                    isLoading: controller.isLoading.value,
                    isFullWidth: true,
                    size: AppButtonSize.large,
                  )),
              if (controller.error.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  controller.error.value,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),
                  TextButton(
                    onPressed: () => Get.toNamed(Routes.login),
                    child: Text(
                      'Sign In',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
