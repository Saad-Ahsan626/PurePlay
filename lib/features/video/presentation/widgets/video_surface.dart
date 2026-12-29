import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/theme/app_colors.dart';
import '../../di/video_player_providers.dart';
import '../notifiers/video_view_notifier.dart';

/// The picture and its subtitles. The only widget that uses `media_kit_video`.
/// It also pauses the video when the app is left, and keeps the screen on.
class VideoSurface extends ConsumerStatefulWidget {
  const VideoSurface({super.key});

  @override
  ConsumerState<VideoSurface> createState() => _VideoSurfaceState();
}

class _VideoSurfaceState extends ConsumerState<VideoSurface> {
  static const _low = EdgeInsets.fromLTRB(24, 0, 24, 24);

  /// Leaves room for the seek bar.
  static const _high = EdgeInsets.fromLTRB(24, 0, 24, 136);

  final _video = GlobalKey<VideoState>();

  @override
  Widget build(BuildContext context) {
    ref.listen(
      videoViewProvider.select((view) => view.showsControls && !view.isSmall),
      (_, isShown) =>
          _video.currentState?.setSubtitleViewPadding(isShown ? _high : _low),
    );
    final controller = ref.watch(videoControllerProvider);
    if (controller == null) return const SizedBox.expand();
    final isFilled = ref.watch(
      videoViewProvider.select((view) => view.isFilled),
    );
    return Video(
      key: _video,
      controller: controller,
      controls: NoVideoControls,
      fit: isFilled ? BoxFit.cover : BoxFit.contain,
      subtitleViewConfiguration: SubtitleViewConfiguration(
        padding: _high,
        textScaler: MediaQuery.textScalerOf(context),
        style: const TextStyle(
          fontSize: 18,
          height: 1.4,
          color: AppColors.warmWhite,
          backgroundColor: AppColors.scrim,
        ),
      ),
    );
  }
}
