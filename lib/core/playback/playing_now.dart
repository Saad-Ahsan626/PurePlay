import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PlayingNow { music, video }

/// Which player started last. Each player announces itself here, and pauses
/// when the other one takes over, so features don't need to know each other.
final playingNowProvider = NotifierProvider<PlayingNowNotifier, PlayingNow?>(
  PlayingNowNotifier.new,
);

class PlayingNowNotifier extends Notifier<PlayingNow?> {
  @override
  PlayingNow? build() => null;

  void started(PlayingNow player) => state = player;
}
