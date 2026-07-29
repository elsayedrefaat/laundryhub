import 'package:equatable/equatable.dart';

/// Everything the Profile screen needs to render its loaded state.
class ProfileData extends Equatable {
  const ProfileData({
    required this.name,
    required this.avatarUrl,
    required this.phoneNumber,
    required this.email,
    required this.ordersCount,
    required this.membershipTier,
    required this.nextPickupLabel,
    required this.savedAddressesCount,
    required this.paymentMethodLabel,
    required this.notificationsEnabled,
    required this.language,
    required this.faceIdEnabled,
    required this.twoFactorEnabled,
    required this.appVersion,
  });

  final String name;

  /// `null` when the user has no profile photo — falls back to a
  /// placeholder avatar icon.
  final String? avatarUrl;

  /// Pre-verified — see the Edit Profile screen, where this is shown
  /// read-only next to a "Verified" label rather than as an editable field
  /// (changing a verified number would need a re-verification flow this
  /// app has no backend for).
  final String phoneNumber;

  final String email;

  final int ordersCount;
  final String membershipTier;
  final String nextPickupLabel;
  final int savedAddressesCount;
  final String paymentMethodLabel;
  final bool notificationsEnabled;
  final String language;
  final bool faceIdEnabled;
  final bool twoFactorEnabled;
  final String appVersion;

  ProfileData copyWith({
    String? name,
    String? email,
    bool? notificationsEnabled,
    String? language,
    bool? faceIdEnabled,
    bool? twoFactorEnabled,
  }) => ProfileData(
    name: name ?? this.name,
    avatarUrl: avatarUrl,
    phoneNumber: phoneNumber,
    email: email ?? this.email,
    ordersCount: ordersCount,
    membershipTier: membershipTier,
    nextPickupLabel: nextPickupLabel,
    savedAddressesCount: savedAddressesCount,
    paymentMethodLabel: paymentMethodLabel,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    language: language ?? this.language,
    faceIdEnabled: faceIdEnabled ?? this.faceIdEnabled,
    twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
    appVersion: appVersion,
  );

  @override
  List<Object?> get props => [
    name,
    avatarUrl,
    phoneNumber,
    email,
    ordersCount,
    membershipTier,
    nextPickupLabel,
    savedAddressesCount,
    paymentMethodLabel,
    notificationsEnabled,
    language,
    faceIdEnabled,
    twoFactorEnabled,
    appVersion,
  ];
}
