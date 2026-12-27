import 'song.dart';

enum RepeatSetting {
  off,
  all,
  one;

  RepeatSetting get next => values[(index + 1) % values.length];
}

/// What the music player is doing now. [queue] is in the order it will play.
class Playback {
  const Playback({
    required this.queue,
    required this.index,
    required this.isPlaying,
    required this.isShuffled,
    required this.repeat,
  });

  const Playback.empty()
    : queue = const [],
      index = 0,
      isPlaying = false,
      isShuffled = false,
      repeat = RepeatSetting.off;

  final List<Song> queue;
  final int index;
  final bool isPlaying;
  final bool isShuffled;
  final RepeatSetting repeat;

  Song? get current => queue.elementAtOrNull(index);
}

class PlaybackPosition {
  const PlaybackPosition({required this.position, required this.duration});

  static const zero = PlaybackPosition(
    position: Duration.zero,
    duration: Duration.zero,
  );

  final Duration position;
  final Duration duration;
}
