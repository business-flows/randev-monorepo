import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Unified text input component with variants
class AppInput extends StatelessWidget {
  final String? label;
  final String? hint;
  final String? helperText;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool readOnly;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool enabled;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  const AppInput({
    super.key,
    this.label,
    this.hint,
    this.helperText,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.onTap,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.enabled = true,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted,
    this.autofocus = false,
  });

  factory AppInput.phone({
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    FormFieldValidator<String>? validator,
    String? hint = 'Phone number',
    Widget? prefixIcon,
    bool enabled = true,
  }) =>
      AppInput(
        label: 'Phone',
        hint: hint,
        controller: controller,
        onChanged: onChanged,
        validator: validator,
        keyboardType: TextInputType.phone,
        prefixIcon: prefixIcon ?? const Icon(Icons.phone_outlined),
        enabled: enabled,
      );

  factory AppInput.search({
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    VoidCallback? onClear,
    String hint = 'Search...',
    bool autofocus = false,
  }) =>
      AppInput(
        hint: hint,
        controller: controller,
        onChanged: onChanged,
        prefixIcon: const Icon(Icons.search, size: 20),
        suffixIcon: controller != null && controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: () {
                  controller.clear();
                  onClear?.call();
                },
              )
            : null,
        autofocus: autofocus,
      );

  factory AppInput.dropdown({
    required String label,
    String? value,
    VoidCallback? onTap,
    String? hint = 'Select...',
  }) =>
      AppInput(
        label: label,
        hint: hint,
        initialValue: value,
        onTap: onTap,
        readOnly: true,
        suffixIcon: const Icon(Icons.arrow_drop_down),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 6),
        ],
        TextFormField(
          controller: controller,
          initialValue: initialValue,
          onChanged: onChanged,
          onTap: onTap,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          obscureText: obscureText,
          readOnly: readOnly,
          maxLines: maxLines,
          minLines: minLines,
          maxLength: maxLength,
          enabled: enabled,
          focusNode: focusNode,
          textInputAction: textInputAction,
          onFieldSubmitted: onSubmitted,
          autofocus: autofocus,
          style: GoogleFonts.poppins(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
            helperText: helperText,
            prefixIcon: prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(left: 12, right: 8),
                    child: prefixIcon,
                  )
                : null,
            prefixIconConstraints: prefixIcon != null
                ? const BoxConstraints(minWidth: 44, minHeight: 40)
                : null,
            suffixIcon: suffixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: suffixIcon,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
