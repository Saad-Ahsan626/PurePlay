import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';
import '../../di/playlists_providers.dart';
import '../../domain/entities/saved_item.dart';
import '../../domain/entities/song_plays.dart';
import '../../domain/usecases/save_song_plays.dart';
import 'saved_list_notifier.dart';

/// Most recently played first.
final songPlaysProvider =
    AsyncNotifierProvider<SongPlaysNotifier, List<SongPlays>>(
      SongPlaysNotifier.new,
    );

class SongPlaysNotifier extends SavedListNotifier<SongPlays> {
  @override
  ResultFuture<List<SongPlays>> read() =>
      ref.watch(getSongPlaysProvider).call();

  @override
  ResultFuture<Unit> save(List<SongPlays> list) =>
      ref.read(saveSongPlaysProvider).call(SaveSongPlaysParams(plays: list));

  Future<void> record(SavedItem song) => change((now) {
    final before = now
        .where((plays) => plays.song.id == song.id)
        .fold(0, (count, plays) => count + plays.count);
    return [
      SongPlays(song: song, count: before + 1, lastPlayed: DateTime.now()),
      for (final plays in now)
        if (plays.song.id != song.id) plays,
    ];
  });

  Future<void> relink(SavedItemFinder finder) => change(
    (now) => finder.relink(
      now,
      itemOf: (plays) => plays.song,
      moveTo: (plays, song) => plays.copyWith(song: song),
    ),
  );
}
