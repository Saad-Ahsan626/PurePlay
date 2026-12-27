import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// One song or video in a list.
class MediaTile extends StatelessWidget {
  const MediaTile({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.duration,
    this.isCurrent = false,
    this.onTap,
    this.action,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final String duration;

  /// Whether this is what is playing now.
  final bool isCurrent;
  final VoidCallback? onTap;

  /// An extra button at the end.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final row = MergeSemantics(
      child: Semantics(
        selected: isCurrent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.thumbnail),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                leading,
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: isCurrent
                            ? text.bodyLarge?.copyWith(
                                color: AppColors.leaderYellow,
                              )
                            : text.bodyLarge,
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  duration,
                  style: text.bodyMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final button = action;
    return button == null
        ? row
        : Row(
            children: [
              Expanded(child: row),
              button,
            ],
          );
  }
}
