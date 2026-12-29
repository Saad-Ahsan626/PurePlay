import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/media_access/domain/entities/library_access.dart';
import '../../../../core/media_access/presentation/widgets/media_async_view.dart';
import '../../../../core/widgets/media_section.dart';
import '../notifiers/songs_notifier.dart';
import '../screens/songs_screen.dart';
import 'play_from_list.dart';
import 'song_tile.dart';

/// The newest songs, with a way to the full list.
class SongsSection extends ConsumerWidget {
  const SongsSection({super.key});

  static const _shown = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(shownSongsProvider);
    final hasSongs = !songs.hasError && (songs.value?.isNotEmpty ?? false);
    return MediaSection(
      title: 'Songs',
      onSeeAll: hasSongs
          ? () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const SongsScreen()))
          : null,
      child: MediaAsyncView(
        value: songs,
        kind: MediaKind.audio,
        emptyMessage: 'No songs found on this phone',
        onScanAgain: ref.read(songsProvider.notifier).scanAgain,
        builder: (items) => Column(
          children: [
            for (final song in items.take(_shown))
              SongTile(
                key: ValueKey(song.id),
                song: song,
                onTap: () => playFromList(context, ref, items, song),
              ),
          ],
        ),
      ),
    );
  }
}
