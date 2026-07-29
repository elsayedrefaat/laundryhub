import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/storage/onboarding_store.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../di/injection_container.dart' as di;
import '../../../../routing/app_routes.dart';
import '../models/onboarding_slide.dart';
import '../widgets/onboarding_footer.dart';
import '../widgets/onboarding_slide_view.dart';

/// The three-slide intro shown once the splash screen hands off, introducing
/// Cleanzy's pickup, tracking, and clean-delivery promises before the Login
/// screen (Figma "Onboarding 1–3", nodes 521:2369 / 523:1933 / 523:1967).
///
/// Swipeable via a [PageView]; the footer's next button advances (and
/// finishes to Login on the last slide), "Skip" jumps straight to Login, and
/// "Back" (last slide only) steps to the previous slide.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  // The illustration factors come straight from the Figma frames
  // (521:2369 / 523:1933 / 523:1967): each character sits in a rounded
  // window laid over the 210×326 card, with the image scaled/offset inside.
  static const _slides = <OnboardingSlide>[
    OnboardingSlide(
      title: 'onboarding_slide1_title',
      description: 'onboarding_slide1_desc',
      illustrationAsset: AppIcons.onboardingPickup,
      windowWidthFactor: 1.262, // 265 / 210
      windowHeightFactor: 1.088, // 354.6 / 326
      windowTopFactor: -0.055, // -18 / 326
      imageTopFactor: 0, // ~0% — image fills the window
      imageHeightFactor: 1.0,
    ),
    OnboardingSlide(
      title: 'onboarding_slide2_title',
      description: 'onboarding_slide2_desc',
      illustrationAsset: AppIcons.onboardingDelivery,
      windowWidthFactor: 1.305, // 274 / 210
      windowHeightFactor: 0.969, // 316 / 326
      windowTopFactor: 0.107, // 35 / 326
      imageTopFactor: -0.160, // -16.04%
      imageHeightFactor: 1.159, // 115.92%
    ),
    OnboardingSlide(
      title: 'onboarding_slide3_title',
      description: 'onboarding_slide3_desc',
      illustrationAsset: AppIcons.onboardingFolded,
      windowWidthFactor: 1.305, // 274 / 210
      windowHeightFactor: 1.028, // 335 / 326
      windowTopFactor: 0.049, // 16 / 326
      imageTopFactor: -0.095, // -9.46%
      imageHeightFactor: 1.094, // 109.35%
    ),
  ];

  static const _transitionDuration = Duration(milliseconds: 320);
  static const _transitionCurve = Curves.easeInOut;

  final PageController _controller = PageController();
  int _index = 0;

  bool get _isLastSlide => _index == _slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Persists that onboarding has been seen (so it never shows again — the
  /// router guard reads this flag) and then hands off to Login.
  Future<void> _finish() async {
    await di.getIt<OnboardingStore>().markSeen();
    if (mounted) context.go(AppRoutes.login);
  }

  void _onNext() {
    if (_isLastSlide) {
      _finish();
    } else {
      _controller.nextPage(duration: _transitionDuration, curve: _transitionCurve);
    }
  }

  /// "Skip" on the early slides jumps to Home; "Back" on the last slide
  /// steps back one slide.
  void _onLeading() {
    if (_isLastSlide) {
      _controller.previousPage(duration: _transitionDuration, curve: _transitionCurve);
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) => OnboardingSlideView(slide: _slides[index]),
              ),
            ),
            Padding(
              padding: AppSpacing.pagePadding,
              child: OnboardingFooter(
                count: _slides.length,
                currentIndex: _index,
                leadingLabel: _isLastSlide ? l10n.t('action_back') : l10n.t('action_skip'),
                onLeadingPressed: _onLeading,
                onNextPressed: _onNext,
              ),
            ),
            const SizedBox(height: AppSpacing.space20),
          ],
        ),
      ),
    );
  }
}
