import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../domain/entities/saved_address.dart';
import '../cubit/addresses_cubit.dart';

/// Add (or, when [existingAddress] is passed, edit) a saved address.
///
/// Figma's mockup ("Add New Address") is reused for editing too, rather
/// than designing a second, near-identical screen — see the Design Gap
/// Policy: no separate "Edit Address" mockup exists, and the two flows
/// only differ in title and initial field values.
class AddEditAddressPage extends StatefulWidget {
  const AddEditAddressPage({super.key, this.existingAddress});

  final SavedAddress? existingAddress;

  @override
  State<AddEditAddressPage> createState() => _AddEditAddressPageState();
}

class _AddEditAddressPageState extends State<AddEditAddressPage> {
  late final _labelController = TextEditingController(text: widget.existingAddress?.label);
  late final _streetController = TextEditingController(text: widget.existingAddress?.streetAddress);
  late final _cityController = TextEditingController(text: widget.existingAddress?.city);

  late bool _isDefault = widget.existingAddress?.isDefault ?? false;

  bool _streetTouched = false;
  bool _isSaving = false;

  bool get _isEditing => widget.existingAddress != null;
  bool get _isStreetValid => _streetController.text.trim().isNotEmpty;
  bool get _isFormValid => _labelController.text.trim().isNotEmpty && _isStreetValid;

  @override
  void dispose() {
    _labelController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _streetTouched = true;
    });
    if (!_isFormValid) return;

    setState(() {
      _isSaving = true;
    });
    final succeeded = await context.read<AddressesCubit>().saveAddress(
      id: widget.existingAddress?.id,
      label: _labelController.text.trim(),
      streetAddress: _streetController.text.trim(),
      city: _cityController.text.trim(),
      isDefault: _isDefault,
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
    final showStreetError = _streetTouched && !_isStreetValid;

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
                          _isEditing ? 'Edit Address' : 'Add New Address',
                          style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    const _FieldLabel('Label'),
                    const SizedBox(height: AppSpacing.space8),
                    _AddressTextField(
                      controller: _labelController,
                      hintText: 'e.g. Home, Work',
                      onChanged: () => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    const _FieldLabel('Street address'),
                    const SizedBox(height: AppSpacing.space8),
                    _AddressTextField(
                      controller: _streetController,
                      hintText: 'Enter your street address',
                      isError: showStreetError,
                      onChanged: () => setState(() {}),
                    ),
                    if (showStreetError) ...[
                      const SizedBox(height: AppSpacing.space4),
                      Text(
                        'Street address is required',
                        style: typography.bodyB5Regular.copyWith(color: AppColors.error),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.space20),
                    const _FieldLabel('City'),
                    const SizedBox(height: AppSpacing.space8),
                    _AddressTextField(
                      controller: _cityController,
                      hintText: 'Enter your city',
                      onChanged: () => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    _DefaultAddressToggle(
                      value: _isDefault,
                      onChanged: (value) => setState(() => _isDefault = value),
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    const _MapVerificationBanner(),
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
                  label: _isSaving ? 'Saving...' : 'Save Address',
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

/// Lets the address being added/edited become the default pickup location —
/// the "DEFAULT" badge shown on the Saved Addresses list previously had no
/// way to ever change, since neither this form nor the repository accepted
/// it. Saving with this on clears `isDefault` on every other saved address.
class _DefaultAddressToggle extends StatelessWidget {
  const _DefaultAddressToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            'Set as default address',
            style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
          ),
        ),
        Switch(value: value, activeTrackColor: AppColors.primary, onChanged: onChanged),
      ],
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

/// A permanent disclaimer, not a conditional validation state: this app has
/// no maps/geocoding integration (see `docs/development/technical_debt.md`),
/// so no address entered here can ever actually be verified. Showing it
/// only sometimes would wrongly imply the other times were verified.
class _MapVerificationBanner extends StatelessWidget {
  const _MapVerificationBanner();

  /// The dark-amber foreground has no shared token yet (single use, unlike
  /// the background — see [AppColors.warningSubtle], which this banner and
  /// the Notifications "offer" icon both use).
  static const _foreground = Color(0xFF9A6B00);

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Container(
      padding: AppSpacing.all12,
      decoration: const BoxDecoration(
        color: AppColors.warningSubtle,
        borderRadius: AppRadius.circular12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: _foreground),
          const SizedBox(width: AppSpacing.space8),
          Expanded(
            child: Text(
              "We couldn't verify this location on the map. Delivery may be delayed.",
              style: typography.bodyB4Regular.copyWith(color: _foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressTextField extends StatelessWidget {
  const _AddressTextField({
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.isError = false,
  });

  final TextEditingController controller;
  final String hintText;
  final VoidCallback onChanged;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final borderColor = isError ? AppColors.error : AppColors.border;

    return TextField(
      controller: controller,
      onChanged: (_) => onChanged(),
      style: typography.bodyB3Regular.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: typography.bodyB3Regular.copyWith(color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: AppSpacing.horizontal16 + AppSpacing.vertical12,
        border: OutlineInputBorder(
          borderRadius: AppRadius.circular12,
          borderSide: BorderSide(color: borderColor, width: isError ? 1 : 0.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.circular12,
          borderSide: BorderSide(color: borderColor, width: isError ? 1 : 0.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.circular12,
          borderSide: BorderSide(color: isError ? AppColors.error : AppColors.primary, width: 1),
        ),
      ),
    );
  }
}
