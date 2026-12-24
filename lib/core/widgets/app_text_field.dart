import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Input teks berlabel di atas field sesuai komponen `Input/Teks` QParkir.
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    this.controller,
    this.initialValue,
    this.isRequired = false,
    this.hintText,
    this.helperText,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.obscureText = false,
    this.enableVisibilityToggle = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffixIcon,
    this.autofillHints,
    this.focusNode,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final bool isRequired;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final bool enableVisibilityToggle;
  final bool enabled;
  final bool readOnly;
  final int maxLines;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText &&
        !widget.enableVisibilityToggle) {
      _obscured = widget.obscureText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    final Widget? effectiveSuffix = widget.enableVisibilityToggle
        ? IconButton(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            tooltip:
                _obscured ? AppStrings.showPassword : AppStrings.hidePassword,
            onPressed: widget.enabled
                ? () => setState(() => _obscured = !_obscured)
                : null,
            icon: Icon(
              _obscured
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: qp.secondaryText,
            ),
          )
        : widget.suffixIcon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text.rich(
          TextSpan(
            text: widget.label,
            style: AppTypography.fieldLabel.copyWith(
              color: qp.secondaryText,
            ),
            children: widget.isRequired
                ? <InlineSpan>[
                    TextSpan(
                      text: ' *',
                      style: AppTypography.fieldLabel.copyWith(
                        color: qp.danger,
                      ),
                    ),
                  ]
                : const <InlineSpan>[],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: widget.controller,
          initialValue: widget.initialValue,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          inputFormatters: widget.inputFormatters,
          obscureText: widget.enableVisibilityToggle
              ? _obscured
              : widget.obscureText,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          maxLines:
              (widget.enableVisibilityToggle ? _obscured : widget.obscureText)
                  ? 1
                  : widget.maxLines,
          autofillHints: widget.autofillHints,
          focusNode: widget.focusNode,
          style: AppTypography.body.copyWith(color: theme.colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: widget.hintText,
            helperText: widget.helperText,
            errorText: widget.errorText,
            prefixIcon: widget.prefixIcon,
            suffixIcon: effectiveSuffix,
          ),
        ),
      ],
    );
  }
}
