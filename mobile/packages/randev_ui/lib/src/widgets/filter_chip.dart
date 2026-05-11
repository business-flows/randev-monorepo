import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Filter chip with active/inactive states
class FilterChipWidget extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback? onTap;
  final Widget? icon;
  final Color? activeColor;

  const FilterChipWidget({
    super.key,
    required this.label,
    this.isActive = false,
    this.onTap,
    this.icon,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = activeColor ?? theme.colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: isActive
              ? null
              : Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? Colors.white : Colors.grey.shade700,
              ),
            ),
            if (isActive) ...[
              const SizedBox(width: 6),
              Icon(Icons.check, size: 14, color: Colors.white.withOpacity(0.8)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Filter chip group
class FilterChipGroup extends StatelessWidget {
  final List<String> options;
  final Set<String> selected;
  final Function(String) onToggle;
  final Axis direction;

  const FilterChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.direction = Axis.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    final children = options.map((option) {
      return Padding(
        padding: const EdgeInsets.only(right: 8, bottom: 8),
        child: FilterChipWidget(
          label: option,
          isActive: selected.contains(option),
          onTap: () => onToggle(option),
        ),
      );
    }).toList();

    return direction == Axis.horizontal
        ? Wrap(children: children)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          );
  }
}
