import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import '../controllers/admin_auth_controller.dart';

/// Admin login screen
class LoginScreen extends GetView<AdminAuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.admin_panel_settings,
                    size: 36, color: Colors.white),
              ),
              const SizedBox(height: 24),
              Text(
                'Randev Admin',
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Platform Management Console',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 40),
              AppInput(
                label: 'Admin Email',
                hint: 'admin@randev.app',
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
              const SizedBox(height: 16),
              AppInput(
                label: 'Password',
                hint: 'Enter password',
                controller: controller.passwordController,
                obscureText: true,
                prefixIcon: const Icon(Icons.lock_outlined),
              ),
              if (controller.error.isNotEmpty) ...[
                const SizedBox(height: 12),
                Obx(() => Text(
                      controller.error.value,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    )),
              ],
              const SizedBox(height: 24),
              Obx(() => AppButton.filled(
                    label: 'Sign In',
                    onPressed: controller.isLoading.value ? null : controller.login,
                    isLoading: controller.isLoading.value,
                    isFullWidth: true,
                    size: AppButtonSize.large,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
