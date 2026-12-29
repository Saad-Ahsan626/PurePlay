import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/core/utils/typedefs.dart';
import 'package:pureplay/features/music/domain/entities/playback.dart';
import 'package:pureplay/features/music/domain/entities/song.dart';
import 'package:pureplay/features/music/domain/repositories/player_repository.dart';

class FakePlayer implements PlayerRepository {
  Playback now = const Playback.empty();
  Failure? failure;
  final seeks = <Duration>[];
  final _playback = StreamController<Playback>.broadcast();
  final unplayable = StreamController<Song>.broadcast();
  final position = StreamController<PlaybackPosition>.broadcast();

  ResultFuture<Unit> _set({
    List<Song>? queue,
    int? index,
    bool? isPlaying,
    bool? isShuffled,
    RepeatSetting? repeat,
  }) async {
    if (failure case final failure?) return Left(failure);
    now = Playback(
      queue: queue ?? now.queue,
      index: index ?? now.index,
      isPlaying: isPlaying ?? now.isPlaying,
      isShuffled: isShuffled ?? now.isShuffled,
      repeat: repeat ?? now.repeat,
    );
    _playback.add(now);
    return const Right(unit);
  }

  int _indexOf(int id) => now.queue.indexWhere((song) => song.id == id);

  @override
  ResultFuture<Unit> start() async => const Right(unit);

  @override
  ResultStream<Playback> watchPlayback() => _playback.stream.map(Right.new);

  @override
  ResultStream<PlaybackPosition> watchPosition() =>
      position.stream.map(Right.new);

  @override
  ResultStream<Song> watchUnplayable() => unplayable.stream.map(Right.new);

  @override
  ResultFuture<Unit> playSongs(List<Song> songs, {required int startIndex}) =>
      _set(queue: songs, index: startIndex, isPlaying: true);

  @override
  ResultFuture<Unit> resume() => _set(isPlaying: true);

  @override
  ResultFuture<Unit> pause() => _set(isPlaying: false);

  @override
  ResultFuture<Unit> skipNext() => _set(index: now.index + 1);

  @override
  ResultFuture<Unit> skipPrevious() => _set(index: now.index - 1);

  @override
  ResultFuture<Unit> skipTo(int songId) =>
      _set(index: _indexOf(songId), isPlaying: true);

  @override
  ResultFuture<Unit> addToQueue(Song song, {required bool next}) {
    if (now.queue.isEmpty) return playSongs([song], startIndex: 0);
    return _set(
      queue: [...now.queue]
        ..insert(next ? now.index + 1 : now.queue.length, song),
    );
  }

  @override
  ResultFuture<Unit> removeFromQueue(int songId) {
    final removed = _indexOf(songId);
    return _set(
      queue: [...now.queue]..removeAt(removed),
      index: removed < now.index ? now.index - 1 : now.index,
    );
  }

  @override
  ResultFuture<Unit> seekTo(Duration position) async {
    seeks.add(position);
    return const Right(unit);
  }

  @override
  ResultFuture<Unit> setShuffle({required bool enabled}) =>
      _set(isShuffled: enabled);

  @override
  ResultFuture<Unit> setRepeat(RepeatSetting repeat) => _set(repeat: repeat);
}
