class MediaTrack {
  const MediaTrack({required this.id, this.title, this.language});

  final String id;
  final String? title;

  /// A language code from the file, such as `urd`.
  final String? language;
}

/// What the video player is doing now.
class VideoPlayback {
  const VideoPlayback({
    this.isPlaying = false,
    this.isLoading = true,
    this.isFinished = false,
    this.isBroken = false,
    this.width = 0,
    this.height = 0,
    this.speed = 1,
    this.audioTracks = const [],
    this.audioId,
    this.subtitles = const [],
    this.subtitleId,
  });

  final bool isPlaying;
  final bool isLoading;
  final bool isFinished;

  /// The file can't be played at all.
  final bool isBroken;
  final int width;
  final int height;
  final double speed;
  final List<MediaTrack> audioTracks;
  final String? audioId;
  final List<MediaTrack> subtitles;

  /// Null when subtitles are off.
  final String? subtitleId;

  bool get hasPicture => width > 0 && height > 0;
  bool get isWide => width >= height;
}

class VideoPosition {
  const VideoPosition({required this.position, required this.duration});

  static const zero = VideoPosition(
    position: Duration.zero,
    duration: Duration.zero,
  );

  final Duration position;
  final Duration duration;
}
