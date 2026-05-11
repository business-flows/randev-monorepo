import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import '../controllers/login_controller.dart';

/// Staff login screen - supports email/password and phone/OTP
class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 48),
              // Logo
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.calendar_today,
                  size: 40,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Randev Store',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Staff & Manager Login',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 48),

              // Login method toggle
              Obx(() => _buildToggle()),
              const SizedBox(height: 24),

              // Form
              Obx(() => controller.usePhoneLogin.value
                  ? _buildPhoneForm()
                  : _buildEmailForm()),

              // Error
              Obx(() => controller.errorMessage.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        controller.errorMessage.value,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : const SizedBox.shrink()),

              const SizedBox(height: 24),

              // Login button
              Obx(() => AppButton.filled(
                    label: controller.usePhoneLogin.value
                        ? (controller.isOtpSent.value ? 'Verify OTP' : 'Send OTP')
                        : 'Sign In',
                    onPressed: controller.isLoading.value
                        ? null
                        : () {
                            if (controller.usePhoneLogin.value) {
                              if (controller.isOtpSent.value) {
                                controller.loginWithPhone();
                              } else {
                                controller.requestOtp();
                              }
                            } else {
                              controller.loginWithEmail();
                            }
                          },
                    isLoading: controller.isLoading.value,
                    isFullWidth: true,
                    size: AppButtonSize.large,
                  )),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (controller.usePhoneLogin.value) {
                  controller.toggleLoginMethod();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: !controller.usePhoneLogin.value
                    ? BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                          ),
                        ],
                      )
                    : null,
                child: Text(
                  'Email',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: !controller.usePhoneLogin.value
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: !controller.usePhoneLogin.value
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (!controller.usePhoneLogin.value) {
                  controller.toggleLoginMethod();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: controller.usePhoneLogin.value
                    ? BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                          ),
                        ],
                      )
                    : null,
                child: Text(
                  'Phone',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: controller.usePhoneLogin.value
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: controller.usePhoneLogin.value
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailForm() {
    return Column(
      children: [
        AppInput(
          label: 'Email',
          hint: 'staff@store.com',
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
      ],
    );
  }

  Widget _buildPhoneForm() {
    return Column(
      children: [
        AppInput(
          label: 'Phone Number',
          hint: '+1 234 567 8900',
          controller: controller.phoneController,
          keyboardType: TextInputType.phone,
          prefixIcon: const Icon(Icons.phone_outlined),
          enabled: !controller.isOtpSent.value,
        ),
        if (controller.isOtpSent.value) ...[
          const SizedBox(height: 16),
          AppInput(
            label: 'OTP Code',
            hint: 'Enter 6-digit code',
            controller: controller.otpController,
            keyboardType: TextInputType.number,
            prefixIcon: const Icon(Icons.security_outlined),
          ),
          const SizedBox(height: 8),
          if (controller.otpCountdown.value > 0)
            Text(
              'Resend in ${controller.otpCountdown.value}s',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            )
          else
            TextButton(
              onPressed: controller.requestOtp,
              child: Text(
                'Resend OTP',
                style: GoogleFonts.poppins(fontSize: 12),
              ),
            ),
        ],
      ],
    );
  }
}
