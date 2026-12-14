import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/responsive_layout.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= AppBreakpoints.wide;

            return SingleChildScrollView(
              child: ResponsiveLayout(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: isWide
                      ? const Row(
                          children: [
                            Expanded(child: _WelcomeCopy()),
                            SizedBox(width: AppSpacing.doubleExtraLarge),
                            _AcademicCard(),
                          ],
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _WelcomeCopy(),
                            SizedBox(height: AppSpacing.doubleExtraLarge),
                            Align(
                              alignment: Alignment.center,
                              child: _AcademicCard(),
                            ),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeCopy extends StatelessWidget {
  const _WelcomeCopy();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.lightSage,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borders),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: AppColors.darkText,
                size: 23,
              ),
            ),
            const SizedBox(width: AppSpacing.medium),
            Text('Study Mate', style: textTheme.titleLarge),
          ],
        ),
        const SizedBox(height: AppSpacing.doubleExtraLarge),
        Text(
          'A calmer way to\nplan your studies.',
          style: textTheme.displaySmall,
        ),
        const SizedBox(height: AppSpacing.large),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            'Make space for what matters. Study Mate helps you bring a little '
            'more clarity and calm to university life.',
            style: textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}

class _AcademicCard extends StatelessWidget {
  const _AcademicCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: 280,
      padding: const EdgeInsets.all(AppSpacing.extraLarge),
      decoration: BoxDecoration(
        color: AppColors.lightSage,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borders),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.butterYellow,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: AppColors.darkText,
              size: 44,
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          Text(
            'Plan with intention',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            'Keep the next small step in focus.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
