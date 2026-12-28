import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/screen_repository.dart';
import '../notifiers/screen_level_notifier.dart';
import '../notifiers/video_player_notifier.dart';
import '../notifiers/video_view_notifier.dart';

/// Tap for the controls, double tap a side to skip, and swipe the left side
/// for brightness or the right side for volume.
class VideoGestures extends ConsumerStatefulWidget {
  const VideoGestures({super.key});

  @override
  ConsumerState<VideoGestures> createState() => _VideoGesturesState();
}

class _VideoGesturesState extends ConsumerState<VideoGestures> {
  static const _skip = Duration(seconds: 10);

  /// Android's own swipes start here.
  static const double _edge = 48;

  Offset _doubleTap = Offset.zero;

  @override
  Widget build(BuildContext context) {
    // Kept alive for as long as the player is open.
    ref.listen(screenLevelProvider, (_, _) {});
    final levels = ref.read(screenLevelProvider.notifier);
    return LayoutBuilder(
      builder: (_, box) {
        bool isLeft(Offset at) => at.dx < box.maxWidth / 2;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: ref.read(videoViewProvider.notifier).toggleControls,
          onDoubleTapDown: (details) => _doubleTap = details.localPosition,
          onDoubleTap: () => ref
              .read(videoPlayerProvider.notifier)
              .skip(isLeft(_doubleTap) ? -_skip : _skip),
          onVerticalDragStart: (details) {
            final at = details.localPosition;
            if (at.dy < _edge || at.dy > box.maxHeight - _edge) return;
            levels.start(
              isLeft(at) ? ScreenLevel.brightness : ScreenLevel.volume,
            );
          },
          onVerticalDragUpdate: (details) =>
              levels.change(-details.delta.dy / (box.maxHeight * 0.8)),
          onVerticalDragEnd: (_) => levels.stop(),
          onVerticalDragCancel: levels.stop,
        );
      },
    );
  }
}
