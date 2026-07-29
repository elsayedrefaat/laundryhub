import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../domain/entities/profile_data.dart';
import '../cubit/profile_cubit.dart';

/// Edit the signed-in user's name and email. Reached from the Profile
/// screen's "Edit profile" row.
///
/// [profile] is passed in via `extra` (same pattern as
/// `AddEditAddressPage`/`OrderDetailPage`) so the form can prefill without
/// this screen needing its own load — it already has everything the
/// Profile tab just fetched.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.profile});

  final ProfileData profile;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final _nameController = TextEditingController(text: widget.profile.name);
  late final _emailController = TextEditingController(text: widget.profile.email);

  bool _isSaving = false;

  bool get _isFormValid =>
      _nameController.text.trim().isNotEmpty && _emailController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_isFormValid) return;
    setState(() {
      _isSaving = true;
    });
    final succeeded = await context.read<ProfileCubit>().updateProfile(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _isSaving = false;
    });
    if (succeeded) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.pagePadding + const EdgeInsets.only(top: AppSpacing.space16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const AppIcon(AppIcons.backArrow, size: 20, semanticLabel: 'Back'),
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        Text(
                          'Edit Profile',
                          style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    const Center(child: _AvatarWithEditBadge()),
                    const SizedBox(height: AppSpacing.space20),
                    const _FieldLabel('Full name'),
                    const SizedBox(height: AppSpacing.space8),
                    _ProfileTextField(
                      controller: _nameController,
                      onChanged: () => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    const _FieldLabel('Phone number'),
                    const SizedBox(height: AppSpacing.space8),
                    _VerifiedPhoneField(phoneNumber: widget.profile.phoneNumber),
                    const SizedBox(height: AppSpacing.space20),
                    const _FieldLabel('Email'),
                    const SizedBox(height: AppSpacing.space8),
                    _ProfileTextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: () => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: AppSpacing.all16,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
              ),
              child: SafeArea(
                top: false,
                child: AppButton(
                  label: _isSaving ? 'Saving...' : 'Save Changes',
                  expand: true,
                  onPressed: _isFormValid && !_isSaving ? _save : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarWithEditBadge extends StatelessWidget {
  const _AvatarWithEditBadge();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: const BoxDecoration(color: AppColors.surfaceTint, shape: BoxShape.circle),
          child: const Center(
            child: AppIcon(AppIcons.navProfilePlaceholder, size: 56, color: AppColors.primary),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              // No image picker/upload integration exists — see this
              // feature's design gap note in docs/development/technical_debt.md.
              onTap: () {},
              customBorder: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: AppIcon(AppIcons.profilePencilEdit, size: 16, color: AppColors.textInverse),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VerifiedPhoneField extends StatelessWidget {
  const _VerifiedPhoneField({required this.phoneNumber});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Container(
      padding: AppSpacing.horizontal16 + AppSpacing.vertical12,
      decoration: BoxDecoration(
        color: AppColors.surfaceTint,
        borderRadius: AppRadius.circular12,
        border: Border.all(color: AppColors.border, width: 0.2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              phoneNumber,
              style: typography.bodyB3Regular.copyWith(color: AppColors.textPrimary),
            ),
          ),
          Text('Verified', style: typography.bodyB3Bold.copyWith(color: AppColors.primary)),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.of(context).bodyB3Bold.copyWith(color: AppColors.textPrimary),
    );
  }
}

class _ProfileTextField extends StatelessWidget {
  const _ProfileTextField({required this.controller, required this.onChanged, this.keyboardType});

  final TextEditingController controller;
  final VoidCallback onChanged;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return TextField(
      controller: controller,
      onChanged: (_) => onChanged(),
      keyboardType: keyboardType,
      style: typography.bodyB3Regular.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: AppSpacing.horizontal16 + AppSpacing.vertical12,
        border: const OutlineInputBorder(
          borderRadius: AppRadius.circular12,
          borderSide: BorderSide(color: AppColors.border, width: 0.2),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.circular12,
          borderSide: BorderSide(color: AppColors.border, width: 0.2),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.circular12,
          borderSide: BorderSide(color: AppColors.primary, width: 1),
        ),
      ),
    );
  }
}
