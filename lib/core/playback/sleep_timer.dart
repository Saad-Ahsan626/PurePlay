import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'playing_now.dart';

/// When playback stops by itself.
class SleepTimer {
  const SleepTimer.after(Duration this.left);

  const SleepTimer.atSongEnd() : left = null;

  /// Null when it waits for the end of the song.
  final Duration? left;

  bool get isAtSongEnd => left == null;
}

/// Null while there is no timer.
final sleepTimerProvider = NotifierProvider<SleepTimerNotifier, SleepTimer?>(
  SleepTimerNotifier.new,
);

class SleepTimerNotifier extends Notifier<SleepTimer?> {
  static const _tick = Duration(seconds: 1);

  Timer? _timer;

  @override
  SleepTimer? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void start(Duration duration) {
    _timer?.cancel();
    state = SleepTimer.after(duration);
    _timer = Timer.periodic(_tick, (_) => _countDown());
  }

  /// The music player calls [finish] when the song is over.
  void startAtSongEnd() {
    _timer?.cancel();
    state = const SleepTimer.atSongEnd();
  }

  void cancel() {
    _timer?.cancel();
    state = null;
  }

  void finish() {
    cancel();
    ref.read(playingNowProvider.notifier).stopAll();
  }

  void _countDown() {
    final left = (state?.left ?? Duration.zero) - _tick;
    if (left <= Duration.zero) {
      finish();
    } else {
      state = SleepTimer.after(left);
    }
  }
}
