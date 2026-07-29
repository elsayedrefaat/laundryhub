import '../../domain/entities/profile_data.dart';

/// Faithful representation of a `public.profiles` row.
///
/// Manual JSON mapping is used deliberately (no code generation step) so the
/// app stays buildable without `build_runner`; `json_serializable` can be
/// layered on later without changing this type's surface.
class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.role,
    this.fullName,
    this.email,
    this.phone,
    this.phoneVerified = false,
    this.avatarPath,
    this.notificationsEnabled = true,
    this.language = 'en',
    this.twoFactorEnabled = false,
    this.isActive = true,
  });

  final String id;
  final String role;
  final String? fullName;
  final String? email;
  final String? phone;
  final bool phoneVerified;

  /// Supabase Storage object path (bucket-relative), NOT a URL. The public /
  /// signed URL is derived at the UI/repository layer via the Storage SDK.
  final String? avatarPath;

  final bool notificationsEnabled;
  final String language;
  final bool twoFactorEnabled;
  final bool isActive;

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] as String,
      role: (map['role'] as String?) ?? 'customer',
      fullName: map['full_name'] as String?,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      phoneVerified: (map['phone_verified'] as bool?) ?? false,
      avatarPath: map['avatar_path'] as String?,
      notificationsEnabled: (map['notifications_enabled'] as bool?) ?? true,
      language: (map['language'] as String?) ?? 'en',
      twoFactorEnabled: (map['two_factor_enabled'] as bool?) ?? false,
      isActive: (map['is_active'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'role': role,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'phone_verified': phoneVerified,
      'avatar_path': avatarPath,
      'notifications_enabled': notificationsEnabled,
      'language': language,
      'two_factor_enabled': twoFactorEnabled,
      'is_active': isActive,
    };
  }

  /// Maps this row onto the existing domain [ProfileData] used by the UI.
  ///
  /// Fields not present on the `profiles` table (order stats, membership tier,
  /// next-pickup, saved-address count, payment label) are derived from other
  /// sources in a later data-migration phase; sensible neutral defaults are
  /// used here so the parallel Supabase repository is a drop-in shape match.
  /// `faceIdEnabled` is intentionally device-local and not backed by the table.
  ProfileData toProfileData({String appVersion = 'Cleanzy', String? avatarUrl}) {
    return ProfileData(
      // Anonymous guest sign-ins (see AuthCubit.loginAsGuest) have no
      // full_name — every other sign-up path requires one, so this only
      // ever applies to them.
      name: fullName ?? 'Guest',
      avatarUrl: avatarUrl,
      phoneNumber: phone ?? '',
      email: email ?? '',
      ordersCount: 0,
      membershipTier: '—',
      nextPickupLabel: '—',
      savedAddressesCount: 0,
      paymentMethodLabel: '—',
      notificationsEnabled: notificationsEnabled,
      language: language,
      faceIdEnabled: false,
      twoFactorEnabled: twoFactorEnabled,
      appVersion: appVersion,
    );
  }
}
