import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_button.dart';

/// Error view with retry action
class ErrorView extends StatelessWidget {
  final String? title;
  final String? message;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final IconData icon;
  final Widget? action;

  const ErrorView({
    super.key,
    this.title,
    this.message,
    this.onRetry,
    this.retryLabel = 'Retry',
    this.icon = Icons.error_outline,
    this.action,
  });

  factory ErrorView.network({
    String? message,
    VoidCallback? onRetry,
  }) =>
      ErrorView(
        title: 'No Connection',
        message: message ?? 'Please check your internet connection and try again.',
        onRetry: onRetry,
        icon: Icons.signal_wifi_off_outlined,
      );

  factory ErrorView.empty({
    String? title,
    String? message,
    VoidCallback? onRefresh,
  }) =>
      ErrorView(
        title: title ?? 'Nothing Found',
        message: message ?? 'There are no items to display.',
        onRetry: onRefresh,
        retryLabel: onRefresh != null ? 'Refresh' : null,
        icon: Icons.inbox_outlined,
      );

  factory ErrorView.serverError({
    String? message,
    VoidCallback? onRetry,
  }) =>
      ErrorView(
        title: 'Something Went Wrong',
        message: message ?? 'We encountered an error. Please try again.',
        onRetry: onRetry,
        icon: Icons.warning_amber_outlined,
      );

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            if (title != null)
              Text(
                title!,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
                textAlign: TextAlign.center,
              ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              AppButton(
                label: retryLabel ?? 'Retry',
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
