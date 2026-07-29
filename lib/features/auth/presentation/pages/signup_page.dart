import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../routing/app_routes.dart';
import '../../domain/entities/sign_up_result.dart';
import '../../presentation/cubit/auth_cubit.dart';
import '../widgets/auth_divider.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_validators.dart';
import '../widgets/social_button.dart';

/// The Sign-Up screen — "Create Account" — with name, email/phone, password
/// and confirm-password inputs, a primary CTA and social sign-in.
///
/// A successful sign-up routes to Home; a failed one shows the backend's
/// error message and stays put. See [_createAccount].
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Validates every field (and that the passwords match), then registers
  /// the account against Supabase Auth.
  ///
  /// Whether that also signs the account in depends on the Supabase
  /// project's "Confirm email" setting: [SignUpAuthenticated] routes to
  /// Home like a normal sign-in, but [SignUpConfirmationRequired] means
  /// there's no session yet — the account exists but needs email
  /// verification first, so this shows that instead of navigating anywhere.
  ///
  /// The screen has a single combined "Email or Phone" field, so — matching
  /// [LoginPage]'s treatment of the same field — its value is sent as the
  /// account email; there is no separate phone field to source a phone from.
  Future<void> _createAccount() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final l10n = context.l10n;
    setState(() => _isSubmitting = true);
    final result = await context.read<AuthCubit>().signUp(
      email: _identifierController.text.trim(),
      password: _passwordController.text,
      fullName: _nameController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.match(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message))),
      (signUpResult) {
        if (signUpResult is SignUpAuthenticated) {
          context.go(AppRoutes.home);
          return;
        }
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.t('auth_signup_confirmation_notice'))));
      },
    );
  }

  /// Real Google/Apple OAuth isn't part of this migration (no OAuth provider
  /// is configured in Supabase yet) — both buttons instead sign in as an
  /// anonymous guest, same success/failure handling as [_createAccount].
  /// Requires the Supabase project's "Allow anonymous sign-ins" setting to
  /// be on; otherwise the backend's error message is shown here.
  Future<void> _socialSignUp() async {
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
      title: l10n.t('auth_create_account_title'),
      subtitle: l10n.t('auth_signup_subtitle'),
      formKey: _formKey,
      children: [
        AuthTextField(
          hintText: l10n.t('auth_full_name'),
          icon: Icons.person_outline,
          controller: _nameController,
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.next,
          validator: (value) => AuthValidators.required(l10n, value, l10n.t('field_full_name')),
        ),
        const SizedBox(height: AppSpacing.space16),
        AuthTextField(
          hintText: l10n.t('auth_email_or_phone'),
          icon: Icons.mail_outline,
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
          textInputAction: TextInputAction.next,
          validator: (value) => AuthValidators.password(l10n, value),
        ),
        const SizedBox(height: AppSpacing.space16),
        AuthTextField(
          hintText: l10n.t('auth_confirm_password'),
          icon: Icons.lock_outline,
          controller: _confirmPasswordController,
          isPassword: true,
          textInputAction: TextInputAction.done,
          validator: (value) =>
              AuthValidators.confirmPassword(l10n, value, _passwordController.text),
        ),
        const SizedBox(height: AppSpacing.space20),
        AuthPrimaryButton(
          label: l10n.t('auth_create_account_button'),
          onPressed: _isSubmitting ? null : _createAccount,
          isLoading: _isSubmitting,
        ),
        const SizedBox(height: AppSpacing.space20),
        const AuthDivider(),
        const SizedBox(height: AppSpacing.space16),
        SocialButtonsRow(onGoogle: _socialSignUp, onApple: _socialSignUp),
        const SizedBox(height: AppSpacing.space20 + AppSpacing.space4),
        AuthFooterLink(
          prompt: l10n.t('auth_already_have_account'),
          action: l10n.t('auth_log_in_button'),
          onTap: () => context.go(AppRoutes.login),
        ),
      ],
    );
  }
}
