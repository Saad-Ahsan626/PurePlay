import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/media_access/domain/entities/library_access.dart';
import '../../core/widgets/message_card.dart';
import '../../features/music/presentation/notifiers/songs_notifier.dart';
import '../../features/music/presentation/widgets/play_from_list.dart';
import '../../features/music/presentation/widgets/song_tile.dart';
import '../../features/playlists/domain/entities/favourite_kind.dart';
import '../../features/playlists/presentation/notifiers/favourites_notifier.dart';
import 'saved_list_scaffold.dart';
import 'saved_media.dart';

/// Favourite, recently played or most played songs.
class SavedSongsScreen extends ConsumerWidget {
  const SavedSongsScreen({super.key, required this.list});

  final SongList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const favourites = FavouriteKind.songs;
    return SavedListScaffold(
      title: list.title,
      kind: MediaKind.audio,
      found: ref.watch(savedSongsProvider(list)),
      empty: MessageCard(
        message: list == SongList.favourites
            ? 'Tap the heart while a song plays to keep it here'
            : 'Songs you listen to will show here',
      ),
      onScanAgain: ref.read(songsProvider.notifier).scanAgain,
      onRemoveMissing: list == SongList.favourites
          ? ref.read(favouritesProvider(favourites).notifier).removeAll
          : null,
      sliver: (songs) => SliverList.builder(
        itemCount: songs.length,
        itemBuilder: (_, index) => SongTile(
          key: ValueKey(songs[index].id),
          song: songs[index],
          onTap: () => playFromList(context, ref, songs, songs[index]),
        ),
      ),
    );
  }
}
