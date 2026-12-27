import '../../domain/entities/playback.dart';
import '../../domain/entities/song.dart';

/// What was playing when the app was last used.
class SavedPlayback {
  const SavedPlayback({
    required this.songs,
    required this.songId,
    required this.position,
    required this.isShuffled,
    required this.repeat,
  });

  final List<Song> songs;
  final int songId;
  final Duration position;
  final bool isShuffled;
  final RepeatSetting repeat;
}
