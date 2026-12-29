import 'dart:io';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/storage/json_file.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/favourite_kind.dart';
import '../../domain/entities/playlist.dart';
import '../../domain/entities/saved_item.dart';
import '../../domain/entities/song_plays.dart';
import '../../domain/repositories/saved_lists_repository.dart';
import '../datasources/saved_list_data_source.dart';
import '../models/saved_list_models.dart';

class SavedListsRepositoryImpl implements SavedListsRepository {
  SavedListsRepositoryImpl(Future<Directory> Function() folder)
    : _favourites = {
        for (final kind in FavouriteKind.values)
          kind: SavedListDataSource(
            JsonFile(folder, 'favourite_${kind.name}.json'),
            fromMap: SavedItemModel.fromMap,
            toMap: SavedItemModel.toMap,
          ),
      },
      _playlists = SavedListDataSource(
        JsonFile(folder, 'playlists.json'),
        fromMap: PlaylistModel.fromMap,
        toMap: PlaylistModel.toMap,
      ),
      _plays = SavedListDataSource(
        JsonFile(folder, 'song_plays.json'),
        fromMap: SongPlaysModel.fromMap,
        toMap: SongPlaysModel.toMap,
      );

  final Map<FavouriteKind, SavedListDataSource<SavedItem>> _favourites;
  final SavedListDataSource<Playlist> _playlists;
  final SavedListDataSource<SongPlays> _plays;

  @override
  ResultFuture<List<SavedItem>> getFavourites(FavouriteKind kind) =>
      _read(_favourites[kind]!, 'Your favourites could not be read');

  @override
  ResultFuture<Unit> saveFavourites(
    FavouriteKind kind,
    List<SavedItem> items,
  ) => _write(_favourites[kind]!, items, 'Your favourites could not be saved');

  @override
  ResultFuture<List<Playlist>> getPlaylists() =>
      _read(_playlists, 'Your playlists could not be read');

  @override
  ResultFuture<Unit> savePlaylists(List<Playlist> playlists) =>
      _write(_playlists, playlists, 'Your playlists could not be saved');

  @override
  ResultFuture<List<SongPlays>> getSongPlays() =>
      _read(_plays, 'Your played songs could not be read');

  @override
  ResultFuture<Unit> saveSongPlays(List<SongPlays> plays) =>
      _write(_plays, plays, 'Your played songs could not be saved');

  ResultFuture<List<T>> _read<T>(
    SavedListDataSource<T> source,
    String message,
  ) async {
    try {
      return Right(await source.read());
    } on Object {
      // A damaged file also throws errors, such as a wrong type.
      return Left(StorageFailure(message));
    }
  }

  ResultFuture<Unit> _write<T>(
    SavedListDataSource<T> source,
    List<T> items,
    String message,
  ) async {
    try {
      await source.write(items);
      return const Right(unit);
    } on Exception {
      return Left(StorageFailure(message));
    }
  }
}
