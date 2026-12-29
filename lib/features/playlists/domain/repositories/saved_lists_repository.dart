import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';
import '../entities/favourite_kind.dart';
import '../entities/playlist.dart';
import '../entities/saved_item.dart';
import '../entities/song_plays.dart';

/// Lists that belong to the user, kept on the phone.
abstract interface class SavedListsRepository {
  /// Newest first.
  ResultFuture<List<SavedItem>> getFavourites(FavouriteKind kind);

  ResultFuture<Unit> saveFavourites(FavouriteKind kind, List<SavedItem> items);

  ResultFuture<List<Playlist>> getPlaylists();

  ResultFuture<Unit> savePlaylists(List<Playlist> playlists);

  ResultFuture<List<SongPlays>> getSongPlays();

  ResultFuture<Unit> saveSongPlays(List<SongPlays> plays);
}
