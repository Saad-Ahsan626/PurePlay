import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import '../../domain/entities/playback.dart';
import '../../domain/entities/song.dart';
import 'play_order.dart';

/// The only place that talks to `just_audio`.
class MusicPlayerDataSource {
  MusicPlayerDataSource() {
    _subscriptions = [
      _player.sequenceStateStream.listen((_) => _publish()),
      _player.playerStateStream.listen((_) => _publish()),
      _player.processingStateStream.listen(_onProcessing),
      _player.errorStream.listen(_onError),
    ];
  }

  static const _restartAfter = Duration(seconds: 3);

  final _player = AudioPlayer();
  final _playback = StreamController<Playback>.broadcast();
  final _unplayable = StreamController<Song>.broadcast();
  final _failedIds = <int>{};
  late final List<StreamSubscription<Object?>> _subscriptions;
  bool _sessionReady = false;

  Stream<Playback> watchPlayback() async* {
    yield _snapshot();
    yield* _playback.stream;
  }

  /// Also updates when the song changes, because the position stream stays
  /// silent while paused and would leave the previous song's length on screen.
  Stream<PlaybackPosition> watchPosition() => Stream.multi((listener) {
    void send(Object? _) => listener.add(_position());
    final subscriptions = [
      _player.positionStream.listen(send),
      _player.currentIndexStream.listen(send),
    ];
    listener.onCancel = () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    };
  });

  PlaybackPosition _position() {
    final now = _player.position;
    // A song's length in the library is known before the player has loaded it.
    final known = _songAt(_player.currentIndex)?.duration ?? Duration.zero;
    final end = known > Duration.zero
        ? known
        : _player.duration ?? Duration.zero;
    return PlaybackPosition(position: now > end ? end : now, duration: end);
  }

  Stream<Song> watchUnplayable() => _unplayable.stream;

  Future<void> playSongs(List<Song> songs, int startIndex) async {
    if (songs.isEmpty) return;
    await _prepareSession();
    _failedIds.clear();
    try {
      await _player.setAudioSources([
        for (final song in songs)
          AudioSource.uri(
            Uri.parse('content://media/external/audio/media/${song.id}'),
            tag: song,
          ),
      ], initialIndex: startIndex);
    } on PlayerInterruptedException {
      return; // Another song was tapped while this one was loading.
    } on PlayerException {
      // _onError skips to the next song.
    }
    _start();
  }

  Future<void> resume() async => _start();

  Future<void> pause() => _player.pause();

  Future<void> skipNext() async {
    // Asking for the next song goes around the end, even without repeat.
    final next = _find(step: 1, wrap: true);
    if (next != null) await _player.seek(Duration.zero, index: next);
  }

  Future<void> skipPrevious() async {
    final previous = _player.position > _restartAfter
        ? null
        : _find(step: -1, wrap: _player.loopMode != LoopMode.off);
    await _player.seek(Duration.zero, index: previous);
  }

  Future<void> skipTo(int songId) async {
    final index = _indexOf(songId);
    if (index < 0) return;
    await _player.seek(Duration.zero, index: index);
    _start();
  }

  Future<void> removeFromQueue(int songId) async {
    final index = _indexOf(songId);
    if (index >= 0) await _player.removeAudioSourceAt(index);
  }

  Future<void> seekTo(Duration position) => _player.seek(position);

  Future<void> setShuffle({required bool enabled}) async {
    // Shuffling keeps the current song first, so nothing is left out.
    if (enabled) await _player.shuffle();
    await _player.setShuffleModeEnabled(enabled);
  }

  Future<void> setRepeat(RepeatSetting repeat) =>
      _player.setLoopMode(switch (repeat) {
        RepeatSetting.off => LoopMode.off,
        RepeatSetting.all => LoopMode.all,
        RepeatSetting.one => LoopMode.one,
      });

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _player.dispose();
    await _playback.close();
    await _unplayable.close();
  }

  /// `play()` only completes when playback stops, so it is not awaited.
  void _start() => unawaited(_player.play().catchError((Object _) {}));

  /// Makes other apps pause their sound when PurePlay starts.
  Future<void> _prepareSession() async {
    if (_sessionReady) return;
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    _sessionReady = true;
  }

  Future<void> _onProcessing(ProcessingState state) async {
    if (state != ProcessingState.completed) return;
    // The queue is finished: wait at its first song.
    await _player.pause();
    final first = _player.effectiveIndices.firstOrNull;
    if (first != null) await _player.seek(Duration.zero, index: first);
  }

  Future<void> _onError(PlayerException error) async {
    final index = error.index ?? _player.currentIndex;
    final song = _songAt(index);
    if (index == null || song == null) return;
    if (_failedIds.add(song.id)) _unplayable.add(song);
    final next = findInOrder(
      _player.effectiveIndices,
      current: index,
      step: 1,
      wrap: _player.loopMode != LoopMode.off,
      skip: _failedIndexes,
    );
    if (next == null) {
      await _player.pause();
    } else {
      await _player.seek(Duration.zero, index: next);
    }
  }

  int? _find({required int step, required bool wrap}) {
    final current = _player.currentIndex;
    if (current == null) return null;
    return findInOrder(
      _player.effectiveIndices,
      current: current,
      step: step,
      wrap: wrap,
      skip: _failedIndexes,
    );
  }

  Set<int> get _failedIndexes => {for (final id in _failedIds) _indexOf(id)};

  int _indexOf(int songId) => _player.sequence.indexWhere(
    (source) => (source.tag as Song).id == songId,
  );

  Song? _songAt(int? index) => index == null
      ? null
      : _player.sequence.elementAtOrNull(index)?.tag as Song?;

  void _publish() => _playback.add(_snapshot());

  Playback _snapshot() {
    final state = _player.sequenceState;
    final queue = [
      for (final source in state.effectiveSequence) source.tag as Song,
    ];
    final current = state.currentSource?.tag as Song?;
    final index = queue.indexWhere((song) => song.id == current?.id);
    return Playback(
      queue: queue,
      index: index < 0 ? 0 : index,
      isPlaying:
          _player.playing &&
          _player.processingState != ProcessingState.completed,
      isShuffled: state.shuffleModeEnabled,
      repeat: switch (state.loopMode) {
        LoopMode.off => RepeatSetting.off,
        LoopMode.all => RepeatSetting.all,
        LoopMode.one => RepeatSetting.one,
      },
    );
  }
}
