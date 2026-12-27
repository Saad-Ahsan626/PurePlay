import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/song.dart';
import '../notifiers/player_notifier.dart';
import '../screens/now_playing_screen.dart';
import 'song_artwork.dart';
import 'song_tile.dart';

/// What is playing, at the bottom of the library. Hidden until a song starts.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playerProvider.select((player) => player.current));
    return SafeArea(
      top: false,
      child: song == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Material(
                color: AppColors.raised,
                clipBehavior: Clip.antiAlias,
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Progress(),
                    Row(
                      children: [
                        Expanded(child: _Song(song: song)),
                        const _PlayPause(),
                        IconButton(
                          tooltip: 'Next song',
                          onPressed: ref.read(playerProvider.notifier).skipNext,
                          icon: const Icon(Icons.skip_next),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Song extends StatelessWidget {
  const _Song({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      hint: 'Open player',
      child: InkWell(
        onTap: () => NowPlayingScreen.open(context),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              SongArtwork(song: song),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyLarge,
                    ),
                    Text(
                      song.byline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayPause extends ConsumerWidget {
  const _PlayPause();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlaying = ref.watch(
      playerProvider.select((player) => player.isPlaying),
    );
    return IconButton(
      tooltip: isPlaying ? 'Pause' : 'Play',
      onPressed: ref.read(playerProvider.notifier).togglePlay,
      icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
    );
  }
}

/// A thin line of tape along the top edge.
class _Progress extends ConsumerWidget {
  const _Progress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final played = ref.watch(
      playbackPositionProvider.select((state) {
        final now = state.value;
        if (now == null || now.duration == Duration.zero) return 0.0;
        return now.position.inMilliseconds / now.duration.inMilliseconds;
      }),
    );
    return FractionallySizedBox(
      widthFactor: played.clamp(0, 1),
      child: const SizedBox(
        height: 2,
        child: ColoredBox(color: AppColors.leaderYellow),
      ),
    );
  }
}
