import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// A titled block on the library screen.
class MediaSection extends StatelessWidget {
  const MediaSection({
    super.key,
    required this.title,
    required this.child,
    this.onSeeAll,
  });

  final String title;
  final Widget child;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ),
              if (onSeeAll != null)
                TextButton(
                  onPressed: onSeeAll,
                  // Ends on the same line as the durations below it.
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.only(left: AppSpacing.md),
                  ),
                  child: Text(
                    'See all',
                    semanticsLabel: 'See all ${title.toLowerCase()}',
                  ),
                ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}
