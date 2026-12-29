import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../features/music/domain/entities/song.dart';
import '../../features/music/presentation/notifiers/songs_notifier.dart';
import '../../features/playlists/domain/entities/favourite_kind.dart';
import '../../features/playlists/domain/entities/saved_item.dart';
import '../../features/playlists/domain/entities/song_plays.dart';
import '../../features/playlists/presentation/notifiers/favourites_notifier.dart';
import '../../features/playlists/presentation/notifiers/playlists_notifier.dart';
import '../../features/playlists/presentation/notifiers/song_plays_notifier.dart';
import '../../features/video/domain/entities/video.dart';
import '../../features/video/presentation/notifiers/videos_notifier.dart';

extension SavedSong on Song {
  SavedItem get saved =>
      SavedItem(id: id, name: title, size: duration.inMilliseconds);
}

extension SavedVideo on Video {
  SavedItem get saved => SavedItem(id: id, name: name, size: sizeBytes);

  /// For the music queue, which plays the sound of a video.
  Song get asSong => Song(
    id: id,
    title: name,
    artist: const None(),
    album: const None(),
    albumId: 0,
    folder: folder,
    duration: duration,
    addedAt: addedAt,
    isVideo: true,
  );
}

/// After each scan, points the saved lists to files that moved.
final savedListsSyncProvider = Provider<void>((ref) {
  void whenRead<T>(
    AsyncValue<List<T>> files,
    SavedItem Function(T) toSaved,
    void Function(SavedItemFinder) then,
  ) {
    final items = files.value;
    if (files.isLoading || files.hasError || items == null) return;
    then(SavedItemFinder(items.map(toSaved)));
  }

  ref
    ..listen(songsProvider, fireImmediately: true, (_, songs) {
      whenRead(songs, (song) => song.saved, (finder) {
        ref
            .read(favouritesProvider(FavouriteKind.songs).notifier)
            .relink(finder);
        ref.read(playlistsProvider.notifier).relink(finder);
        ref.read(songPlaysProvider.notifier).relink(finder);
      });
    })
    ..listen(videosProvider, fireImmediately: true, (_, videos) {
      whenRead(
        videos,
        (video) => video.saved,
        ref.read(favouritesProvider(FavouriteKind.videos).notifier).relink,
      );
    });
});

/// The files of a list that are on the phone, and the ids of the others.
typedef Found<T> = ({List<T> items, Set<int> missing});

final _songsByIdProvider = Provider(
  (ref) => ref
      .watch(songsProvider)
      .whenData((songs) => {for (final song in songs) song.id: song}),
);

final _videosByIdProvider = Provider(
  (ref) => ref
      .watch(videosProvider)
      .whenData((videos) => {for (final video in videos) video.id: video}),
);

AsyncValue<Found<T>> _find<T>(
  AsyncValue<Map<int, T>> library,
  AsyncValue<Iterable<SavedItem>> saved,
) {
  for (final value in [library, saved]) {
    if (value.hasError) return AsyncError(value.error!, value.stackTrace!);
  }
  final files = library.value;
  final items = saved.value;
  if (files == null || items == null) return const AsyncLoading();
  return AsyncData((
    items: [for (final item in items) ?files[item.id]],
    missing: {
      for (final item in items)
        if (!files.containsKey(item.id)) item.id,
    },
  ));
}

/// Lists that PurePlay fills by itself or from the heart button.
enum SongList {
  favourites('Favourite songs'),
  recent('Recently played'),
  most('Most played');

  const SongList(this.title);

  final String title;
}

final savedSongsProvider = Provider.family<AsyncValue<Found<Song>>, SongList>((
  ref,
  list,
) {
  const shown = 50;
  final library = ref.watch(_songsByIdProvider);
  if (list == SongList.favourites) {
    return _find(library, ref.watch(favouritesProvider(FavouriteKind.songs)));
  }
  final plays = ref.watch(songPlaysProvider).whenData((plays) {
    // Already sorted by the last time they were played.
    final sorted = list == SongList.recent
        ? plays
        : ([...plays]..sort(_mostPlayedFirst));
    return sorted.map((plays) => plays.song);
  });
  return _find(library, plays).whenData(
    (found) => (items: found.items.take(shown).toList(), missing: const {}),
  );
});

int _mostPlayedFirst(SongPlays a, SongPlays b) => a.count != b.count
    ? b.count.compareTo(a.count)
    : b.lastPlayed.compareTo(a.lastPlayed);

final playlistSongsProvider = Provider.family<AsyncValue<Found<Song>>, int>(
  (ref, playlistId) => _find(
    ref.watch(_songsByIdProvider),
    ref
        .watch(playlistsProvider)
        .whenData(
          (playlists) => playlists
              .where((playlist) => playlist.id == playlistId)
              .expand((playlist) => playlist.songs),
        ),
  ),
);

final favouriteVideosProvider = Provider(
  (ref) => _find(
    ref.watch(_videosByIdProvider),
    ref.watch(favouritesProvider(FavouriteKind.videos)),
  ),
);
