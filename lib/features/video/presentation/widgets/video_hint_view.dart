import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../notifiers/video_view_notifier.dart';

class VideoHintView extends ConsumerWidget {
  const VideoHintView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hint = ref.watch(videoViewProvider.select((view) => view.hint));
    if (hint == null) return const SizedBox.shrink();
    final icon = switch (hint.kind) {
      VideoHintKind.message => null,
      VideoHintKind.brightness => Icons.brightness_6_outlined,
      VideoHintKind.volume =>
        hint.level == 0 ? Icons.volume_off_outlined : Icons.volume_up_outlined,
      VideoHintKind.back => Icons.fast_rewind,
      VideoHintKind.forward => Icons.fast_forward,
    };
    final name = switch (hint.kind) {
      VideoHintKind.message => null,
      VideoHintKind.brightness => 'Brightness',
      VideoHintKind.volume => 'Volume',
      VideoHintKind.back => 'Back',
      VideoHintKind.forward => 'Forward',
    };
    return IgnorePointer(
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              kToolbarHeight + AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: Semantics(
              liveRegion: true,
              child: Material(
                color: AppColors.track,
                borderRadius: BorderRadius.circular(AppRadius.thumbnail),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, semanticLabel: name),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      if (hint.level case final level?) ...[
                        ExcludeSemantics(
                          child: SizedBox(
                            width: 96,
                            child: LinearProgressIndicator(
                              value: level,
                              minHeight: 4,
                              backgroundColor: AppColors.graphite,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Flexible(
                        child: Text(
                          hint.text,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
