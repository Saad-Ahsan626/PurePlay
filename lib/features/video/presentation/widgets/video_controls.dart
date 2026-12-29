import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/sleep_timer_button.dart';
import '../../../../core/widgets/tape_seek_bar.dart';
import '../../domain/entities/video.dart';
import '../../domain/entities/video_playback.dart';
import '../notifiers/video_player_notifier.dart';
import '../notifiers/video_view_notifier.dart';
import '../video_extras.dart';
import 'video_sheets.dart';

/// Everything over the picture. Empty places let gestures through.
class VideoControls extends ConsumerWidget {
  const VideoControls({super.key, required this.video});

  final Video video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isShown = ref.watch(
      videoViewProvider.select((view) => view.showsControls),
    );
    final view = ref.read(videoViewProvider.notifier);
    // A screen reader can't tap an empty picture, so it always has controls.
    if (!isShown && !MediaQuery.accessibleNavigationOf(context)) {
      return const Center(child: _Loading());
    }
    return Listener(
      onPointerDown: (_) => view.keepControls(),
      onPointerUp: (_) => view.hideControlsSoon(),
      onPointerCancel: (_) => view.hideControlsSoon(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(child: ColoredBox(color: AppColors.scrim)),
          SafeArea(
            child: Column(
              children: [
                _TopBar(video: video),
                const Expanded(child: Center(child: _Transport())),
                const _BottomBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.video});

  final Video video;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    children: [
      const BackButton(),
      Expanded(
        child: Text(
          video.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      ?ref.watch(videoButtonsProvider)?.call(video),
      const SleepTimerButton(),
      IconButton(
        tooltip: 'Small window',
        onPressed: ref.read(videoViewProvider.notifier).openSmallWindow,
        icon: const Icon(Icons.picture_in_picture_alt_outlined),
      ),
      const SizedBox(width: AppSpacing.sm),
    ],
  );
}

class _Loading extends ConsumerWidget {
  const _Loading();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(
      videoPlayerProvider.select((player) => player.isLoading),
    );
    return isLoading
        ? const CircularProgressIndicator(semanticsLabel: 'Loading')
        : const SizedBox.shrink();
  }
}

class _Transport extends ConsumerWidget {
  const _Transport();

  static const _skip = Duration(seconds: 10);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (isBroken, isLoading) = ref.watch(
      videoPlayerProvider.select((p) => (p.isBroken, p.isLoading)),
    );
    if (isBroken) {
      return Text(
        "This file can't be played",
        style: Theme.of(context).textTheme.bodyLarge,
      );
    }
    final player = ref.read(videoPlayerProvider.notifier);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Back 10 seconds',
          iconSize: 36,
          onPressed: () => player.skip(-_skip),
          icon: const Icon(Icons.replay_10),
        ),
        const SizedBox(width: AppSpacing.xxl),
        SizedBox.square(
          dimension: 72,
          child: isLoading ? const Center(child: _Loading()) : const _Play(),
        ),
        const SizedBox(width: AppSpacing.xxl),
        IconButton(
          tooltip: 'Forward 10 seconds',
          iconSize: 36,
          onPressed: () => player.skip(_skip),
          icon: const Icon(Icons.forward_10),
        ),
      ],
    );
  }
}

class _Play extends ConsumerWidget {
  const _Play();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (label, icon) = ref.watch(
      videoPlayerProvider.select(
        (player) => switch (player) {
          VideoPlayback(isPlaying: true) => ('Pause', Icons.pause),
          VideoPlayback(isFinished: true) => ('Play again', Icons.replay),
          _ => ('Play', Icons.play_arrow),
        },
      ),
    );
    return IconButton(
      tooltip: label,
      onPressed: ref.read(videoPlayerProvider.notifier).togglePlay,
      iconSize: 36,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.leaderYellow,
        foregroundColor: AppColors.graphite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.playButton),
        ),
      ),
      icon: Icon(icon),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SeekBar(),
        Row(children: [_Speed(), _Tracks(), Spacer(), _Fit(), _Turn()]),
      ],
    ),
  );
}

class _SeekBar extends ConsumerWidget {
  const _SeekBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(videoPositionProvider).value ?? VideoPosition.zero;
    return TapeSeekBar(
      position: now.position,
      duration: now.duration,
      timeColor: AppColors.warmWhite,
      onSeek: ref.read(videoPlayerProvider.notifier).seekTo,
    );
  }
}

class _Speed extends ConsumerWidget {
  const _Speed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speed = ref.watch(
      videoPlayerProvider.select((player) => player.speed),
    );
    return TextButton(
      onPressed: () => showSpeeds(context),
      child: Text(speedName(speed), semanticsLabel: 'Speed $speed'),
    );
  }
}

class _Tracks extends StatelessWidget {
  const _Tracks();

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Subtitles and audio',
    onPressed: () => showTracks(context),
    icon: const Icon(Icons.subtitles_outlined),
  );
}

class _Fit extends ConsumerWidget {
  const _Fit();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFilled = ref.watch(
      videoViewProvider.select((view) => view.isFilled),
    );
    return IconButton(
      tooltip: isFilled ? 'Show the whole picture' : 'Fill the screen',
      onPressed: ref.read(videoViewProvider.notifier).toggleFill,
      icon: Icon(isFilled ? Icons.fit_screen_outlined : Icons.crop_free),
    );
  }
}

class _Turn extends ConsumerWidget {
  const _Turn();

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: 'Turn the screen',
    onPressed: () => ref
        .read(videoViewProvider.notifier)
        .turn(
          isWide: MediaQuery.orientationOf(context) == Orientation.portrait,
        ),
    icon: const Icon(Icons.screen_rotation_outlined),
  );
}
