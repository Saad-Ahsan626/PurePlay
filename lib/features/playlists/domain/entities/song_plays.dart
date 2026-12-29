import 'saved_item.dart';

/// How often a song was played, and when it was last.
class SongPlays {
  const SongPlays({
    required this.song,
    required this.count,
    required this.lastPlayed,
  });

  final SavedItem song;
  final int count;
  final DateTime lastPlayed;

  SongPlays copyWith({SavedItem? song, int? count, DateTime? lastPlayed}) =>
      SongPlays(
        song: song ?? this.song,
        count: count ?? this.count,
        lastPlayed: lastPlayed ?? this.lastPlayed,
      );
}
