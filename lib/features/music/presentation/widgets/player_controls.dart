import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/playback.dart';
import '../notifiers/player_notifier.dart';

/// Shuffle, previous, play, next and repeat.
class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [_Shuffle(), _Previous(), _Play(), _Next(), _Repeat()],
    );
  }
}

class _Play extends ConsumerWidget {
  const _Play();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlaying = ref.watch(
      playerProvider.select((player) => player.isPlaying),
    );
    return IconButton(
      tooltip: isPlaying ? 'Pause' : 'Play',
      onPressed: ref.read(playerProvider.notifier).togglePlay,
      iconSize: 36,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(72),
        backgroundColor: AppColors.leaderYellow,
        foregroundColor: AppColors.graphite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.playButton),
        ),
      ),
      icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
    );
  }
}

class _Previous extends ConsumerWidget {
  const _Previous();

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: 'Previous song',
    iconSize: 36,
    onPressed: ref.read(playerProvider.notifier).skipPrevious,
    icon: const Icon(Icons.skip_previous),
  );
}

class _Next extends ConsumerWidget {
  const _Next();

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: 'Next song',
    iconSize: 36,
    onPressed: ref.read(playerProvider.notifier).skipNext,
    icon: const Icon(Icons.skip_next),
  );
}

class _Shuffle extends ConsumerWidget {
  const _Shuffle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOn = ref.watch(
      playerProvider.select((player) => player.isShuffled),
    );
    return _Toggle(
      isOn: isOn,
      tooltip: isOn ? 'Shuffle is on' : 'Shuffle is off',
      icon: Icons.shuffle,
      onPressed: ref.read(playerProvider.notifier).toggleShuffle,
    );
  }
}

class _Repeat extends ConsumerWidget {
  const _Repeat();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repeat = ref.watch(playerProvider.select((player) => player.repeat));
    return _Toggle(
      isOn: repeat != RepeatSetting.off,
      tooltip: switch (repeat) {
        RepeatSetting.off => 'Repeat is off',
        RepeatSetting.all => 'Repeating all songs',
        RepeatSetting.one => 'Repeating this song',
      },
      icon: repeat == RepeatSetting.one ? Icons.repeat_one : Icons.repeat,
      onPressed: ref.read(playerProvider.notifier).changeRepeat,
    );
  }
}

/// On is brighter and underlined, so it doesn't depend on colour alone.
class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.isOn,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final bool isOn;
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = isOn ? AppColors.warmWhite : AppColors.softGrey;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 2),
          SizedBox(
            width: 16,
            height: 2,
            child: isOn ? ColoredBox(color: color) : null,
          ),
        ],
      ),
    );
  }
}
