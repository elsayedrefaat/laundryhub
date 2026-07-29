import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Asset paths for every icon exported from the Figma icon libraries (or,
/// where noted, substituted with a Flutter icon — see
/// `docs/design-system/icons.md` for the full source/replacement record).
///
/// Never reference an `assets/icons/...` path directly in a widget — go
/// through these constants and render them with [AppIcon] so every icon
/// usage stays traceable to its Figma source.
abstract final class AppIcons {
  static const String notification = 'assets/icons/common/notification.svg';
  static const String location = 'assets/icons/common/location.svg';
  static const String chevronDown = 'assets/icons/common/chevron_down.svg';
  static const String addCircleSolid = 'assets/icons/common/add_circle_solid.svg';

  static const String wavingHand = 'assets/icons/home/waving_hand.svg';
  static const String promoGift = 'assets/icons/home/promo_gift.svg';

  static const String navHome = 'assets/icons/nav/home_outline.svg';
  static const String navOrders = 'assets/icons/nav/orders.svg';
  static const String navProfilePlaceholder = 'assets/icons/nav/profile_placeholder.svg';

  static const String laundryMachine = 'assets/icons/services/laundry_machine.svg';
  static const String washAndIron = 'assets/icons/services/wash_and_iron.svg';
  static const String ironOnly = 'assets/icons/services/iron_only.svg';
  static const String dryClean = 'assets/icons/services/dry_clean.svg';
  static const String specialCare = 'assets/icons/services/special_care.svg';
  static const String laundryBag = 'assets/icons/services/laundry_bag.svg';

  static const String backArrow = 'assets/icons/common/back_arrow.svg';
  static const String orderConfirmed = 'assets/icons/common/order_confirmed.svg';

  /// Substitute for the Figma `arrow-right-01-round` icon used by the
  /// Onboarding "next" button — hand-authored to match its rounded style
  /// (see `docs/design-system/icons.md`), tinted white at the call site.
  static const String arrowRight = 'assets/icons/common/arrow_right.svg';

  /// Brand logos for the auth screens' social sign-in buttons. Multi-color
  /// artwork — render with `color: null` so they keep their brand colors.
  static const String google = 'assets/icons/common/google.svg';
  static const String apple = 'assets/icons/common/apple.svg';

  static const String ordersTruck = 'assets/icons/orders/truck.svg';
  static const String ordersTimelineCheck = 'assets/icons/orders/timeline_check.svg';
  static const String ordersTrackingPin = 'assets/icons/orders/tracking_pin.svg';

  /// Placeholder for the Orders screen's "live tracking" preview — see
  /// `docs/design-system/icons.md` for why this is a static image, not a
  /// live map.
  static const String ordersLiveTrackingPlaceholder =
      'assets/images/orders/live_tracking_placeholder.png';

  static const String profileFile = 'assets/icons/profile/file.svg';
  static const String profilePencilEdit = 'assets/icons/profile/pencil_edit.svg';
  static const String profilePayment = 'assets/icons/profile/payment.svg';
  static const String profileHelp = 'assets/icons/profile/help.svg';
  static const String profileGlobe = 'assets/icons/profile/globe.svg';
  static const String profileSecurityCheck = 'assets/icons/profile/security_check.svg';
  static const String profileChevronRight = 'assets/icons/profile/chevron_right.svg';
  static const String profileGoldMedal = 'assets/icons/profile/gold_medal.svg';
  static const String profileCalendar = 'assets/icons/profile/calendar.svg';

  /// The splash screen's logo mark, pre-cropped to the glyph (see
  /// `docs/design-system/icons.md`) — a raster, not an SVG, so it's
  /// rendered with `Image.asset` rather than [AppIcon].
  static const String splashLogo = 'assets/images/splash/splash_logo.png';

  /// The Onboarding slide illustrations — full-resolution transparent
  /// character cut-outs exported from Figma, composited over an in-code
  /// gradient card by `OnboardingIllustration`. Rasters rendered with
  /// `Image.asset`, not [AppIcon].
  static const String onboardingPickup = 'assets/images/onboarding/pickup.png';
  static const String onboardingDelivery = 'assets/images/onboarding/delivery.png';
  static const String onboardingFolded = 'assets/images/onboarding/folded.png';
}

/// Renders a bundled [AppIcons] SVG asset.
///
/// Monochrome UI icons (e.g. [AppIcons.notification]) were exported with a
/// neutral fill and are meant to be recolored via [color]. Multi-color
/// illustrations (e.g. [AppIcons.washAndIron], [AppIcons.promoGift]) should
/// be left with `color: null` so their original artwork renders unmodified.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.asset, {
    super.key,
    this.size = 24,
    this.width,
    this.height,
    this.color,
    this.semanticLabel,
  });

  /// One of the [AppIcons] constants.
  final String asset;

  /// Rendered width and height, in logical pixels, for a square icon.
  /// Ignored if [width] or [height] is set.
  final double size;

  /// Overrides [size] for a non-square asset (e.g. [AppIcons.promoGift]).
  final double? width;
  final double? height;

  /// Tint applied via [BlendMode.srcIn]. Leave `null` for multi-color
  /// illustrations that should render with their original artwork colors.
  final Color? color;

  /// Accessibility label announced by screen readers. Leave `null` for
  /// purely decorative icons (e.g. alongside a text label that already
  /// conveys the meaning).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: width ?? size,
      height: height ?? size,
      colorFilter: color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
    );
  }
}
