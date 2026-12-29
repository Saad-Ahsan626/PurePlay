import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/messages/message_notifier.dart';
import '../../../../core/playback/playing_now.dart';
import '../../../../core/playback/sleep_timer.dart';
import '../../../../core/utils/typedefs.dart';
import '../../di/player_providers.dart';
import '../../domain/entities/playback.dart';
import '../../domain/entities/song.dart';
import '../../domain/usecases/add_to_queue.dart';
import '../../domain/usecases/play_songs.dart';
import '../../domain/usecases/remove_from_queue.dart';
import '../../domain/usecases/seek_to.dart';
import '../../domain/usecases/set_repeat.dart';
import '../../domain/usecases/set_shuffle.dart';
import '../../domain/usecases/skip_to_song.dart';

final playerProvider = NotifierProvider<PlayerNotifier, Playback>(
  PlayerNotifier.new,
);

/// Changes many times a second, so only the seek bars may watch it.
final playbackPositionProvider = StreamProvider.autoDispose<PlaybackPosition>(
  (ref) => ref
      .watch(watchPositionProvider)
      .call()
      .map(
        (result) =>
            result.fold((failure) => throw failure, (position) => position),
      ),
);

class PlayerNotifier extends Notifier<Playback> {
  static const _end = Duration(milliseconds: 400);

  StreamSubscription<Object?>? _songEnd;

  @override
  Playback build() {
    final playback = ref
        .watch(watchPlaybackProvider)
        .call()
        .listen(
          (result) => result.fold((failure) => _show(failure.message), _update),
        );
    final unplayable = ref
        .watch(watchUnplayableProvider)
        .call()
        .listen((_) => _show("This file can't be played"));
    ref
      ..listen(playingNowProvider, (_, player) {
        if (player != PlayingNow.music && state.isPlaying) togglePlay();
      })
      ..listen(
        sleepTimerProvider.select((timer) => timer?.isAtSongEnd ?? false),
        (_, waits) => waits ? _waitForSongEnd() : _songEnd?.cancel(),
      )
      ..onDispose(() => _songEnd?.cancel())
      ..onDispose(playback.cancel)
      ..onDispose(unplayable.cancel);
    return const Playback.empty();
  }

  /// Stops just before the end, because the next song follows without a gap.
  void _waitForSongEnd() {
    _songEnd?.cancel();
    _songEnd = ref.read(watchPositionProvider).call().listen((result) {
      result.match((_) {}, (now) {
        final left = now.duration - now.position;
        if (state.isPlaying && now.duration > Duration.zero && left <= _end) {
          ref.read(sleepTimerProvider.notifier).finish();
        }
      });
    });
  }

  void _update(Playback now) {
    if (now.isPlaying && !state.isPlaying) {
      ref.read(playingNowProvider.notifier).started(PlayingNow.music);
    }
    state = now;
  }

  Future<void> play(List<Song> songs, {required int startIndex}) => _run(
    ref
        .read(playSongsProvider)
        .call(PlaySongsParams(songs: songs, startIndex: startIndex)),
  );

  Future<void> togglePlay() => _run(
    state.isPlaying
        ? ref.read(pausePlaybackProvider).call()
        : ref.read(resumePlaybackProvider).call(),
  );

  Future<void> skipNext() => _run(ref.read(skipNextProvider).call());

  Future<void> skipPrevious() => _run(ref.read(skipPreviousProvider).call());

  Future<void> skipTo(Song song) => _run(
    ref.read(skipToSongProvider).call(SkipToSongParams(songId: song.id)),
  );

  Future<void> addToQueue(Song song, {required bool next}) async {
    if (state.current?.id == song.id) return _show('Already playing');
    final startsNow = state.queue.isEmpty;
    final result = await ref
        .read(addToQueueProvider)
        .call(AddToQueueParams(song: song, next: next));
    if (!ref.mounted) return;
    result.match((failure) => _show(failure.message), (_) {
      if (!startsNow) _show(next ? 'Plays next' : 'Added to queue');
    });
  }

  Future<void> remove(Song song) => _run(
    ref
        .read(removeFromQueueProvider)
        .call(RemoveFromQueueParams(songId: song.id)),
  );

  Future<void> seekTo(Duration position) =>
      _run(ref.read(seekToProvider).call(SeekToParams(position: position)));

  Future<void> toggleShuffle() => _run(
    ref
        .read(setShuffleProvider)
        .call(SetShuffleParams(enabled: !state.isShuffled)),
  );

  Future<void> changeRepeat() => _run(
    ref
        .read(setRepeatProvider)
        .call(SetRepeatParams(repeat: state.repeat.next)),
  );

  Future<void> _run(ResultFuture<Unit> action) async {
    final result = await action;
    if (ref.mounted) result.match((failure) => _show(failure.message), (_) {});
  }

  void _show(String text) => ref.read(messageProvider.notifier).show(text);
}
