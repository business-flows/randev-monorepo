import 'package:flutter/material.dart';

/// Unified card component with variants
class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double borderRadius;
  final Color? color;
  final double? elevation;
  final Border? border;
  final EdgeInsets? margin;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 16,
    this.color,
    this.elevation,
    this.border,
    this.margin,
  });

  factory AppCard.elevated({
    required Widget child,
    VoidCallback? onTap,
    EdgeInsets padding = const EdgeInsets.all(16),
    double borderRadius = 16,
    Color? color,
    double elevation = 2,
    EdgeInsets? margin,
  }) =>
      AppCard(
        child: child,
        onTap: onTap,
        padding: padding,
        borderRadius: borderRadius,
        color: color,
        elevation: elevation,
        margin: margin,
      );

  factory AppCard.outlined({
    required Widget child,
    VoidCallback? onTap,
    EdgeInsets padding = const EdgeInsets.all(16),
    double borderRadius = 16,
    Color? color,
    Border? border,
    EdgeInsets? margin,
  }) =>
      AppCard(
        child: child,
        onTap: onTap,
        padding: padding,
        borderRadius: borderRadius,
        color: color,
        border: border ?? Border.all(color: Colors.grey.shade200),
        margin: margin,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: elevation != null
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06 * (elevation ?? 1)),
                  blurRadius: (elevation ?? 1) * 4,
                  offset: Offset(0, (elevation ?? 1) * 1.5),
                ),
              ]
            : null,
      ),
      child: child,
    );

    if (onTap != null) {
      card = GestureDetector(
        onTap: onTap,
        child: card,
      );
    }

    return card;
  }
}
