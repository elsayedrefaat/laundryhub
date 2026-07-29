import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_card.dart';

/// Questions this screen lists but has no answer content for — see this
/// feature's design gap note in docs/development/technical_debt.md.
const _faqQuestions = [
  'How do I reschedule a pickup?',
  'What if an item is damaged?',
  'How do refunds work?',
];

/// Static help content. Reached from the Profile screen's "Help & support"
/// row.
class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: AppSpacing.pagePadding + AppSpacing.vertical8,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const AppIcon(AppIcons.backArrow, size: 20, semanticLabel: 'Back'),
                  ),
                  const SizedBox(width: AppSpacing.space4),
                  Text(
                    'Help & Support',
                    style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.pagePadding + const EdgeInsets.only(bottom: AppSpacing.space20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      // No live chat backend exists — see this feature's
                      // design gap note in docs/development/technical_debt.md.
                      onTap: () {},
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.iconBackground,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: AppIcon(
                                AppIcons.profileHelp,
                                size: 20,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Chat with support',
                                  style: typography.bodyB3Bold.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Typically replies within 3 minutes',
                                  style: typography.bodyB5Regular.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const AppIcon(
                            AppIcons.profileChevronRight,
                            size: 20,
                            color: AppColors.textBlack,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    Text(
                      'FREQUENTLY ASKED',
                      style: typography.bodyB5Bold.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    for (final question in _faqQuestions) _FaqRow(question: question),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqRow extends StatelessWidget {
  const _FaqRow({required this.question});

  final String question;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return InkWell(
      // No answer content exists for any FAQ — see this feature's design
      // gap note in docs/development/technical_debt.md.
      onTap: () {},
      child: Container(
        padding: AppSpacing.vertical16,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                question,
                style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
              ),
            ),
            const AppIcon(AppIcons.profileChevronRight, size: 20, color: AppColors.textBlack),
          ],
        ),
      ),
    );
  }
}
