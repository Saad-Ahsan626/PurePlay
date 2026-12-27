import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// A titled block on the library screen.
class MediaSection extends StatelessWidget {
  const MediaSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }
}
