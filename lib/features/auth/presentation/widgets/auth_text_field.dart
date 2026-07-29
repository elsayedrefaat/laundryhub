import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import 'auth_colors.dart';

/// A single auth form input: a rounded, filled field with a leading icon,
/// placeholder text, and — for passwords — a trailing show/hide toggle.
///
/// Backed by a [TextFormField] so it participates in the enclosing [Form]'s
/// validation; pass a [validator] to make the field required (or enforce any
/// other rule). Errors render beneath the field and turn its border red.
/// Manages its own obscure state when [isPassword] is set.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.hintText,
    required this.icon,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.isPassword = false,
    this.validator,
  });

  final String hintText;
  final IconData icon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool isPassword;

  /// Returns an error message when the value is invalid, or `null` when valid.
  final FormFieldValidator<String>? validator;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late bool _obscured = widget.isPassword;

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: AppRadius.circular16,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: _obscured,
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: typography.bodyB3Regular.copyWith(color: AppColors.textPrimary),
      cursorColor: AuthColors.accent,
      decoration: InputDecoration(
        filled: true,
        fillColor: AuthColors.fieldFill,
        hintText: widget.hintText,
        hintStyle: typography.bodyB3Regular.copyWith(color: AppColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        prefixIcon: Padding(
          // Directional (start/end), not left/right, so the icon's internal
          // spacing mirrors correctly under RTL (Arabic).
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.space16,
            end: AppSpacing.space12,
          ),
          child: Icon(widget.icon, size: 22, color: AuthColors.accent),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: widget.isPassword
            ? _EyeToggle(obscured: _obscured, onTap: () => setState(() => _obscured = !_obscured))
            : null,
        border: _border(AuthColors.fieldBorder),
        enabledBorder: _border(AuthColors.fieldBorder),
        focusedBorder: _border(AuthColors.accent, 1.5),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error, 1.5),
        errorStyle: typography.bodyB5Regular.copyWith(color: AppColors.error),
      ),
    );
  }
}

class _EyeToggle extends StatelessWidget {
  const _EyeToggle({required this.obscured, required this.onTap});

  final bool obscured;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 22,
        color: AppColors.textSecondary,
      ),
      splashRadius: 20,
      tooltip: obscured ? l10n.t('auth_show_password') : l10n.t('auth_hide_password'),
    );
  }
}
