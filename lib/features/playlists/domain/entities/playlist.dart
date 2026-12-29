import 'saved_item.dart';

class Playlist {
  const Playlist({required this.id, required this.name, required this.songs});

  final int id;
  final String name;
  final List<SavedItem> songs;

  bool contains(int songId) => songs.any((song) => song.id == songId);

  Playlist copyWith({String? name, List<SavedItem>? songs}) =>
      Playlist(id: id, name: name ?? this.name, songs: songs ?? this.songs);

  /// Puts the songs in the order of [ids]. Songs that are not in [ids], because
  /// their file can't be found now, keep their place.
  Playlist inOrder(List<int> ids) {
    final byId = {for (final song in songs) song.id: song};
    final next = [for (final id in ids) ?byId[id]].iterator;
    final moving = ids.toSet();
    return copyWith(
      songs: [
        for (final song in songs)
          if (!moving.contains(song.id))
            song
          else if (next.moveNext())
            next.current,
      ],
    );
  }
}
