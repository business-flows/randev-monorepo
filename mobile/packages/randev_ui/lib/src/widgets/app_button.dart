import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Unified button component with variants
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? icon;
  final bool isLoading;
  final bool isFullWidth;
  final double? borderRadius;
  final EdgeInsets? padding;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.borderRadius,
    this.padding,
  });

  factory AppButton.filled({
    required String label,
    VoidCallback? onPressed,
    AppButtonSize size = AppButtonSize.medium,
    Widget? icon,
    bool isLoading = false,
    bool isFullWidth = false,
  }) =>
      AppButton(
        label: label,
        onPressed: onPressed,
        variant: AppButtonVariant.filled,
        size: size,
        icon: icon,
        isLoading: isLoading,
        isFullWidth: isFullWidth,
      );

  factory AppButton.outlined({
    required String label,
    VoidCallback? onPressed,
    AppButtonSize size = AppButtonSize.medium,
    Widget? icon,
    bool isLoading = false,
    bool isFullWidth = false,
  }) =>
      AppButton(
        label: label,
        onPressed: onPressed,
        variant: AppButtonVariant.outlined,
        size: size,
        icon: icon,
        isLoading: isLoading,
        isFullWidth: isFullWidth,
      );

  factory AppButton.ghost({
    required String label,
    VoidCallback? onPressed,
    AppButtonSize size = AppButtonSize.medium,
    Widget? icon,
    bool isLoading = false,
  }) =>
      AppButton(
        label: label,
        onPressed: onPressed,
        variant: AppButtonVariant.ghost,
        size: size,
        icon: icon,
        isLoading: isLoading,
      );

  factory AppButton.danger({
    required String label,
    VoidCallback? onPressed,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool isFullWidth = false,
  }) =>
      AppButton(
        label: label,
        onPressed: onPressed,
        variant: AppButtonVariant.danger,
        size: size,
        isLoading: isLoading,
        isFullWidth: isFullWidth,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget buttonContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null && !isLoading) ...[
          icon!,
          const SizedBox(width: 8),
        ],
        if (isLoading)
          SizedBox(
            width: _getLoaderSize(),
            height: _getLoaderSize(),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(_getLoaderColor(theme)),
            ),
          )
        else
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: _getFontSize(),
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );

    final buttonStyle = _buildButtonStyle(theme);

    Widget button = switch (variant) {
      AppButtonVariant.filled => ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: buttonStyle as ButtonStyle,
          child: buttonContent,
        ),
      AppButtonVariant.outlined => OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: buttonStyle as ButtonStyle,
          child: buttonContent,
        ),
      AppButtonVariant.ghost => TextButton(
          onPressed: isLoading ? null : onPressed,
          style: buttonStyle as ButtonStyle,
          child: buttonContent,
        ),
      AppButtonVariant.danger => ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: theme.colorScheme.error,
            padding: padding ?? _getPadding(),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12),
            ),
            textStyle: GoogleFonts.poppins(
              fontSize: _getFontSize(),
              fontWeight: FontWeight.w600,
            ),
          ),
          child: buttonContent,
        ),
    };

    if (isFullWidth) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return button;
  }

  ButtonStyle _buildButtonStyle(ThemeData theme) {
    final padding = this.padding ?? _getPadding();
    final radius = BorderRadius.circular(borderRadius ?? 12);

    return switch (variant) {
      AppButtonVariant.filled => ElevatedButton.styleFrom(
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      AppButtonVariant.outlined => OutlinedButton.styleFrom(
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      AppButtonVariant.ghost => TextButton.styleFrom(
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      AppButtonVariant.danger => ElevatedButton.styleFrom(
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
    };
  }

  double _getFontSize() => switch (size) {
    AppButtonSize.small => 12,
    AppButtonSize.medium => 14,
    AppButtonSize.large => 16,
  };

  EdgeInsets _getPadding() => switch (size) {
    AppButtonSize.small => const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    AppButtonSize.medium => const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    AppButtonSize.large => const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
  };

  double _getLoaderSize() => switch (size) {
    AppButtonSize.small => 14,
    AppButtonSize.medium => 16,
    AppButtonSize.large => 20,
  };

  Color _getLoaderColor(ThemeData theme) => switch (variant) {
    AppButtonVariant.filled => Colors.white,
    AppButtonVariant.outlined => theme.colorScheme.primary,
    AppButtonVariant.ghost => theme.colorScheme.primary,
    AppButtonVariant.danger => Colors.white,
  };
}

enum AppButtonVariant { filled, outlined, ghost, danger }
enum AppButtonSize { small, medium, large }
