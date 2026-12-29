import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/video.dart';
import '../notifiers/video_player_notifier.dart';
import '../notifiers/video_view_notifier.dart';
import '../widgets/video_controls.dart';
import '../widgets/video_gestures.dart';
import '../widgets/video_hint_view.dart';
import '../widgets/video_surface.dart';

class VideoPlayerScreen extends ConsumerStatefulWidget {
  const VideoPlayerScreen({super.key, required this.video, this.from});

  final Video video;

  /// Where to start. Null continues from the last time.
  final Duration? from;

  static Future<void> open(
    BuildContext context,
    Video video, {
    Duration? from,
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => VideoPlayerScreen(video: video, from: from),
    ),
  );

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(videoPlayerProvider.notifier)
          .open(widget.video, from: widget.from);
    });
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    SystemChrome.setPreferredOrientations(const []);
    super.dispose();
  }

  void _turn(bool? isWide) {
    if (isWide == null) return;
    SystemChrome.setPreferredOrientations(
      isWide
          ? const [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ]
          : const [DeviceOrientation.portraitUp],
    );
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(videoPlayerProvider, (_, _) {}) // Keeps the player open.
      ..listen(videoViewProvider.select((view) => view.isWide), (_, isWide) {
        _turn(isWide);
      });
    final isSmall = ref.watch(videoViewProvider.select((view) => view.isSmall));
    return PopScope(
      onPopInvokedWithResult: (_, _) =>
          ref.read(videoPlayerProvider.notifier).savePlace(),
      child: Scaffold(
        backgroundColor: AppColors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const VideoSurface(),
            if (!isSmall) ...[
              const VideoGestures(),
              VideoControls(video: widget.video),
              const VideoHintView(),
            ],
          ],
        ),
      ),
    );
  }
}
