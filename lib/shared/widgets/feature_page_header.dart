import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

class FeaturePageHeader extends StatelessWidget {
  const FeaturePageHeader({
    required this.title,
    required this.description,
    this.action,
    super.key,
  });

  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.small / 2),
        Text(description, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.large),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (action == null || constraints.maxWidth < 560) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleBlock,
                if (action != null) ...[
                  const SizedBox(height: AppSpacing.medium),
                  action!,
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: titleBlock),
              const SizedBox(width: AppSpacing.medium),
              action!,
            ],
          );
        },
      ),
    );
  }
}
