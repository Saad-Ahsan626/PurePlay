/// How far a video was watched.
class WatchedVideo {
  const WatchedVideo({required this.position, required this.duration});

  final Duration position;
  final Duration duration;

  double get fraction => duration == Duration.zero
      ? 0
      : (position.inMilliseconds / duration.inMilliseconds).clamp(0, 1);

  /// False just after the start, and for the credits at the end.
  bool get isWorthContinuing =>
      position >= const Duration(seconds: 5) && fraction < 0.95;
}
