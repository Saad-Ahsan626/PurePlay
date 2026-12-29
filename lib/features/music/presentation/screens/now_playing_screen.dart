import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/sleep_timer_button.dart';
import '../../../../core/widgets/tape_seek_bar.dart';
import '../../domain/entities/playback.dart';
import '../notifiers/player_notifier.dart';
import '../song_extras.dart';
import '../widgets/player_controls.dart';
import '../widgets/song_artwork.dart';
import '../widgets/song_tile.dart';
import 'lyrics_screen.dart';
import 'queue_screen.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => const NowPlayingScreen(),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playerProvider.select((player) => player.current));
    if (song == null) return const Scaffold();
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Close player',
          onPressed: Navigator.of(context).pop,
          icon: const Icon(Icons.expand_more),
        ),
        title: Text('Playing from ${song.folder}', style: text.bodyMedium),
        actions: [
          const SleepTimerButton(forSongs: true),
          IconButton(
            tooltip: 'Lyrics',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const LyricsScreen()),
            ),
            icon: const Icon(Icons.lyrics_outlined),
          ),
          IconButton(
            tooltip: 'Queue',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const QueueScreen()),
            ),
            icon: const Icon(Icons.queue_music),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (_, box) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SongArtwork.large(
                    song: song,
                    side: min(
                      box.maxWidth - AppSpacing.xl * 2,
                      box.maxHeight * 0.55,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              song.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleLarge,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              song.byline,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      ?ref.watch(songButtonsProvider)?.call(song),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const _SeekBar(),
                  const SizedBox(height: AppSpacing.lg),
                  const PlayerControls(),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The only part of this screen that rebuilds while a song plays.
class _SeekBar extends ConsumerWidget {
  const _SeekBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now =
        ref.watch(playbackPositionProvider).value ?? PlaybackPosition.zero;
    return TapeSeekBar(
      position: now.position,
      duration: now.duration,
      onSeek: ref.read(playerProvider.notifier).seekTo,
    );
  }
}
