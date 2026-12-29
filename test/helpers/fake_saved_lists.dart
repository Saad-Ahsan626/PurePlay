import 'package:fpdart/fpdart.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/core/utils/typedefs.dart';
import 'package:pureplay/features/playlists/domain/entities/favourite_kind.dart';
import 'package:pureplay/features/playlists/domain/entities/playlist.dart';
import 'package:pureplay/features/playlists/domain/entities/saved_item.dart';
import 'package:pureplay/features/playlists/domain/entities/song_plays.dart';
import 'package:pureplay/features/playlists/domain/repositories/saved_lists_repository.dart';

class FakeSavedLists implements SavedListsRepository {
  Map<FavouriteKind, List<SavedItem>> favourites = {};
  List<Playlist> playlists = const [];
  List<SongPlays> plays = const [];
  Failure? readFailure;
  Failure? saveFailure;
  int saves = 0;

  ResultFuture<T> _read<T>(T value) async => switch (readFailure) {
    final failure? => Left(failure),
    null => Right(value),
  };

  ResultFuture<Unit> _save(void Function() action) async {
    if (saveFailure case final failure?) return Left(failure);
    saves++;
    action();
    return const Right(unit);
  }

  @override
  ResultFuture<List<SavedItem>> getFavourites(FavouriteKind kind) =>
      _read(favourites[kind] ?? const []);

  @override
  ResultFuture<Unit> saveFavourites(
    FavouriteKind kind,
    List<SavedItem> items,
  ) => _save(() => favourites[kind] = items);

  @override
  ResultFuture<List<Playlist>> getPlaylists() => _read(playlists);

  @override
  ResultFuture<Unit> savePlaylists(List<Playlist> playlists) =>
      _save(() => this.playlists = playlists);

  @override
  ResultFuture<List<SongPlays>> getSongPlays() => _read(plays);

  @override
  ResultFuture<Unit> saveSongPlays(List<SongPlays> plays) =>
      _save(() => this.plays = plays);
}
