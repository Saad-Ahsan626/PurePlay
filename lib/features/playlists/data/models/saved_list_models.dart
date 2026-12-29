import '../../domain/entities/playlist.dart';
import '../../domain/entities/saved_item.dart';
import '../../domain/entities/song_plays.dart';

/// How each kind of row looks in its file.
typedef JsonRow = Map<String, Object?>;

abstract final class SavedItemModel {
  static SavedItem fromMap(JsonRow row) => SavedItem(
    id: row['id']! as int,
    name: row['name']! as String,
    size: row['size']! as int,
  );

  static JsonRow toMap(SavedItem item) => {
    'id': item.id,
    'name': item.name,
    'size': item.size,
  };
}

abstract final class PlaylistModel {
  static Playlist fromMap(JsonRow row) => Playlist(
    id: row['id']! as int,
    name: row['name']! as String,
    songs: [
      for (final song in row['songs']! as List<Object?>)
        SavedItemModel.fromMap(song! as JsonRow),
    ],
  );

  static JsonRow toMap(Playlist playlist) => {
    'id': playlist.id,
    'name': playlist.name,
    'songs': [for (final song in playlist.songs) SavedItemModel.toMap(song)],
  };
}

abstract final class SongPlaysModel {
  static SongPlays fromMap(JsonRow row) => SongPlays(
    song: SavedItemModel.fromMap(row['song']! as JsonRow),
    count: row['count']! as int,
    lastPlayed: DateTime.fromMillisecondsSinceEpoch(row['lastPlayed']! as int),
  );

  static JsonRow toMap(SongPlays plays) => {
    'song': SavedItemModel.toMap(plays.song),
    'count': plays.count,
    'lastPlayed': plays.lastPlayed.millisecondsSinceEpoch,
  };
}
