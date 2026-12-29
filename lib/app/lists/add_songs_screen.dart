import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/media_list_scaffold.dart';
import '../../core/widgets/media_search_field.dart';
import '../../core/widgets/message_card.dart';
import '../../features/music/domain/entities/song.dart';
import '../../features/music/presentation/notifiers/song_list_notifier.dart';
import '../../features/music/presentation/notifiers/songs_notifier.dart';
import '../../features/music/presentation/widgets/song_tile.dart';
import '../../features/playlists/presentation/notifiers/playlists_notifier.dart';
import 'saved_media.dart';

/// Every song on the phone, to put in a playlist or take out again.
class AddSongsScreen extends ConsumerWidget {
  const AddSongsScreen({super.key, required this.playlistId});

  final int playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MediaListScaffold(
    title: 'Add songs',
    search: MediaSearchField(
      hint: 'Search songs',
      onChanged: ref.read(songListProvider.notifier).search,
    ),
    options: const [],
    onScanAgain: ref.read(songsProvider.notifier).scanAgain,
    sliver: _Songs(playlistId: playlistId),
  );
}

class _Songs extends ConsumerWidget {
  const _Songs({required this.playlistId});

  final int playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = [
      for (final row in ref.watch(songListRowsProvider))
        if (row is SongRow) row.song,
    ];
    if (songs.isEmpty) {
      return const SliverToBoxAdapter(
        child: MessageCard(message: 'No songs found'),
      );
    }
    return SliverList.builder(
      itemCount: songs.length,
      itemBuilder: (_, index) => _Song(
        key: ValueKey(songs[index].id),
        playlistId: playlistId,
        song: songs[index],
      ),
    );
  }
}

class _Song extends ConsumerWidget {
  const _Song({super.key, required this.playlistId, required this.song});

  final int playlistId;
  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdded = ref.watch(
      playlistsProvider.select(
        (state) =>
            state.value?.any(
              (playlist) =>
                  playlist.id == playlistId && playlist.contains(song.id),
            ) ??
            false,
      ),
    );
    void toggle() =>
        ref.read(playlistsProvider.notifier).toggle(playlistId, song.saved);
    return SongTile(
      song: song,
      onTap: toggle,
      action: IconButton(
        tooltip: isAdded ? 'Take out ${song.title}' : 'Add ${song.title}',
        onPressed: toggle,
        icon: Icon(isAdded ? Icons.check : Icons.add),
      ),
    );
  }
}
