import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../routing/app_routes.dart';
import '../../presentation/cubit/auth_cubit.dart';
import '../widgets/auth_colors.dart';
import '../widgets/auth_divider.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_validators.dart';
import '../widgets/social_button.dart';

/// The Login screen — "Welcome Back!" — with email/phone + password inputs,
/// remember-me, forgot-password, a primary CTA and social sign-in.
///
/// A successful sign-in routes to Home; a failed one shows the backend's
/// error message and stays put. See [_signIn].
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Validates the form and, only when every field is filled in correctly,
  /// signs in against Supabase Auth — routing to Home on success, or
  /// showing the failure's message on the form otherwise.
  Future<void> _signIn() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final result = await context.read<AuthCubit>().login(
      email: _identifierController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.match(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => context.go(AppRoutes.home),
    );
  }

  Future<void> _forgotPassword() async {
    final l10n = context.l10n;
    final email = _identifierController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.t('auth_enter_email_first'))));
      return;
    }

    final result = await context.read<AuthCubit>().forgotPassword(email);
    if (!mounted) return;

    result.match(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.t('auth_password_reset_sent')))),
    );
  }

  /// Real Google/Apple OAuth isn't part of this migration (no OAuth provider
  /// is configured in Supabase yet) — both buttons instead sign in as an
  /// anonymous guest, same success/failure handling as [_signIn]. Requires
  /// the Supabase project's "Allow anonymous sign-ins" setting to be on;
  /// otherwise the backend's error message is shown here.
  Future<void> _socialSignIn() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    final result = await context.read<AuthCubit>().loginAsGuest();
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.match(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => context.go(AppRoutes.home),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthScaffold(
      title: l10n.t('auth_welcome_back'),
      subtitle: l10n.t('auth_login_subtitle'),
      formKey: _formKey,
      children: [
        AuthTextField(
          hintText: l10n.t('auth_email_or_phone'),
          icon: Icons.person_outline,
          controller: _identifierController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          validator: (value) =>
              AuthValidators.required(l10n, value, l10n.t('field_email_or_phone')),
        ),
        const SizedBox(height: AppSpacing.space16),
        AuthTextField(
          hintText: l10n.t('auth_password'),
          icon: Icons.lock_outline,
          controller: _passwordController,
          isPassword: true,
          textInputAction: TextInputAction.done,
          validator: (value) => AuthValidators.password(l10n, value),
        ),
        const SizedBox(height: AppSpacing.space12),
        _RememberForgotRow(
          rememberMe: _rememberMe,
          onRememberChanged: (value) => setState(() => _rememberMe = value),
          onForgot: _forgotPassword,
        ),
        const SizedBox(height: AppSpacing.space20),
        AuthPrimaryButton(
          label: l10n.t('auth_log_in_button'),
          onPressed: _isSubmitting ? null : _signIn,
          isLoading: _isSubmitting,
        ),
        const SizedBox(height: AppSpacing.space20),
        const AuthDivider(),
        const SizedBox(height: AppSpacing.space16),
        SocialButtonsRow(onGoogle: _socialSignIn, onApple: _socialSignIn),
        const SizedBox(height: AppSpacing.space20 + AppSpacing.space4),
        AuthFooterLink(
          prompt: l10n.t('auth_dont_have_account'),
          action: l10n.t('auth_sign_up'),
          onTap: () => context.go(AppRoutes.signup),
        ),
      ],
    );
  }
}

class _RememberForgotRow extends StatelessWidget {
  const _RememberForgotRow({
    required this.rememberMe,
    required this.onRememberChanged,
    required this.onForgot,
  });

  final bool rememberMe;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onForgot;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final l10n = context.l10n;
    return Row(
      children: [
        SizedBox(
          width: 22,
          height: 22,
          child: Checkbox(
            value: rememberMe,
            onChanged: (value) => onRememberChanged(value ?? false),
            activeColor: AuthColors.accent,
            side: const BorderSide(color: AppColors.divider, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        Text(
          l10n.t('auth_remember_me'),
          style: typography.bodyB4Regular.copyWith(color: AppColors.textPrimary),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onForgot,
          child: Semantics(
            button: true,
            child: Text(
              l10n.t('auth_forgot_password'),
              style: typography.bodyB4Bold.copyWith(color: AuthColors.accent),
            ),
          ),
        ),
      ],
    );
  }
}
