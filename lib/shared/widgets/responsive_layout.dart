import 'package:flutter/material.dart';

import '../../core/constants/app_breakpoints.dart';
import '../../core/constants/app_spacing.dart';

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    required this.child,
    this.maxWidth = 1120,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = switch (constraints.maxWidth) {
          >= AppBreakpoints.wide => AppSpacing.doubleExtraLarge,
          >= AppBreakpoints.medium => AppSpacing.extraLarge,
          _ => AppSpacing.medium,
        };

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
