import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PlayingNow { music, video }

/// Which player may play now. Each player announces itself here when it starts,
/// and pauses when that is no longer its own turn, so features don't need to
/// know each other.
final playingNowProvider = NotifierProvider<PlayingNowNotifier, PlayingNow?>(
  PlayingNowNotifier.new,
);

class PlayingNowNotifier extends Notifier<PlayingNow?> {
  @override
  PlayingNow? build() => null;

  void started(PlayingNow player) => state = player;

  /// Pauses whatever is playing.
  void stopAll() => state = null;
}
