import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import '../../domain/entities/playback.dart';
import '../../domain/entities/song.dart';
import '../models/saved_playback.dart';
import 'play_order.dart';
import 'queue_order.dart';

/// Where Android keeps a song, or a video whose sound is played.
String songUri(Song song) =>
    'content://media/external/${song.isVideo ? 'video' : 'audio'}/media/${song.id}';

/// The picture of a song. Android 10 and newer read it from the song, older ones
/// from its album, and those have none for a video.
String? artUriOf(Song song, {required bool songsHaveArt}) {
  if (songsHaveArt) return songUri(song);
  return song.isVideo
      ? null
      : 'content://media/external/audio/albumart/${song.albumId}';
}

/// The only place that talks to `just_audio`.
class MusicPlayerDataSource {
  MusicPlayerDataSource() {
    _subscriptions = [
      _player.sequenceStateStream.listen((_) => _publish()),
      _player.playerStateStream.listen((_) => _publish()),
      _player.processingStateStream.listen(_onProcessing),
      _player.errorStream.listen(_onError),
      _player.playbackEventStream.listen((_) => _changes.add(null)),
    ];
  }

  static const _restartAfter = Duration(seconds: 3);

  // Calls and unplugged headphones are handled below.
  final _player = AudioPlayer(handleInterruptions: false);
  final _playback = StreamController<Playback>.broadcast();
  final _unplayable = StreamController<Song>.broadcast();
  final _changes = StreamController<void>.broadcast();
  final _failedIds = <int>{};
  late final List<StreamSubscription<Object?>> _subscriptions;
  QueueOrder _order = QueueOrder();
  Future<void>? _session;
  bool _isInterrupted = false;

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

  /// Anything that changed: the song, play or pause, or a jump in position.
  Stream<void> get changes => _changes.stream;

  /// Where Android mixes this player's sound, for the equaliser.
  Stream<int?> get audioSessions => _player.androidAudioSessionIdStream;

  /// The songs in list order, whatever shuffle does.
  List<Song> get songs => [
    for (final source in _player.sequence) source.tag as Song,
  ];

  Song? get currentSong => _songAt(_player.currentIndex);

  Duration get position => _player.position;

  Playback get playback => _snapshot();

  /// Paused by something short, such as a call. Music comes back after it.
  bool get isInterrupted => _isInterrupted;

  /// Loads what was playing last time, without starting it.
  Future<void> restore(SavedPlayback saved) async {
    final index = saved.songs.indexWhere((song) => song.id == saved.songId);
    if (index < 0 || _player.sequence.isNotEmpty) return;
    try {
      await setRepeat(saved.repeat);
      await _player.setAudioSources(
        _sources(saved.songs),
        shuffleOrder: _order = QueueOrder(),
        initialIndex: index,
        initialPosition: saved.position,
      );
      await setShuffle(enabled: saved.isShuffled);
    } on PlayerInterruptedException {
      // A song was tapped before this finished, which matters more.
    } on PlayerException {
      // The file is gone or access was taken away: start with nothing.
      await _player.clearAudioSources();
    }
  }

  Future<void> playSongs(List<Song> songs, int startIndex) async {
    if (songs.isEmpty) return;
    await _prepareSession();
    _failedIds.clear();
    try {
      await _player.setAudioSources(
        _sources(songs),
        shuffleOrder: _order = QueueOrder(),
        initialIndex: startIndex,
      );
    } on PlayerInterruptedException {
      return; // Another song was tapped while this one was loading.
    } on PlayerException {
      // _onError skips to the next song.
    }
    _start();
  }

  Future<void> resume() async {
    await _prepareSession();
    _start();
  }

  Future<void> pause() async {
    _isInterrupted = false;
    await _player.pause();
    _publish();
  }

  /// Frees the decoder. [resume] continues from the same place.
  Future<void> stop() {
    _isInterrupted = false;
    return _player.stop();
  }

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
    await _prepareSession();
    await _player.seek(Duration.zero, index: index);
    _start();
  }

  Future<void> removeFromQueue(int songId) async {
    final index = _indexOf(songId);
    if (index >= 0) await _player.removeAudioSourceAt(index);
  }

  /// Puts [song] after the current one, or at the end. It is moved when it is
  /// already in the queue, and starts at once when nothing else is.
  Future<void> addToQueue(Song song, {required bool next}) async {
    if (_player.sequence.isEmpty) return playSongs([song], 0);
    if (currentSong?.id == song.id) return;
    final before = _player.currentIndex ?? 0;
    final old = _indexOf(song.id);
    // Counted here, because the player reports its new index a moment later.
    final current = old >= 0 && old < before ? before - 1 : before;
    await removeFromQueue(song.id);
    _failedIds.remove(song.id);
    _order.follow = next ? current : null;
    await _player.insertAudioSource(
      next ? current + 1 : _player.sequence.length,
      _source(song),
    );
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
    await _changes.close();
  }

  List<AudioSource> _sources(List<Song> songs) => [
    for (final song in songs) _source(song),
  ];

  AudioSource _source(Song song) =>
      AudioSource.uri(Uri.parse(songUri(song)), tag: song);

  /// `play()` only completes when playback stops, so it is not awaited.
  void _start() {
    _isInterrupted = false;
    unawaited(_player.play().catchError((Object _) {}));
  }

  /// Makes other apps pause their sound when PurePlay starts, and the other
  /// way round. Only the first call does the work.
  Future<void> _prepareSession() => _session ??= () async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    _subscriptions
      ..add(session.becomingNoisyEventStream.listen((_) => pause()))
      ..add(session.interruptionEventStream.listen(_onInterruption));
  }();

  void _onInterruption(AudioInterruptionEvent event) {
    // Android lowers the volume itself for short sounds such as directions.
    if (event.type == AudioInterruptionType.duck) return;
    if (!event.begin) {
      if (_isInterrupted && event.type == AudioInterruptionType.pause) _start();
      return;
    }
    if (!_player.playing) return;
    // Another player taking over is not short, so music stays paused.
    _isInterrupted = event.type == AudioInterruptionType.pause;
    unawaited(_player.pause());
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

  void _publish() {
    _playback.add(_snapshot());
    _changes.add(null);
  }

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
