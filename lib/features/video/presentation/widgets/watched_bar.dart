import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../notifiers/watch_history_notifier.dart';

/// How far a video was watched, along the bottom of its picture.
class WatchedBar extends ConsumerWidget {
  const WatchedBar({super.key, required this.videoId});

  final int videoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watched = ref.watch(
      watchHistoryProvider.select((history) => history.value?[videoId]),
    );
    if (watched == null) return const SizedBox.shrink();
    return Semantics(
      label: 'Watched ${(watched.fraction * 100).round()}%',
      child: LinearProgressIndicator(
        value: watched.fraction,
        minHeight: 4,
        color: AppColors.warmWhite,
        backgroundColor: AppColors.track,
      ),
    );
  }
}
