import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../domain/entities/video_playback.dart';
import '../models/subtitle_file.dart';
import 'screen_data_source.dart';

/// The only place that talks to `media_kit`.
class VideoPlayerDataSource {
  VideoPlayerDataSource(this._screen) {
    MediaKit.ensureInitialized();
    _player = Player();
    controller = VideoController(_player);
    final events = _player.stream;
    _subscriptions = [
      for (final event in <Stream<Object?>>[
        events.playing,
        events.buffering,
        events.completed,
        events.duration,
        events.width,
        events.height,
        events.rate,
        events.track,
      ])
        event.listen((_) => _publish()),
      events.tracks.listen(_onTracks),
      events.error.listen((_) => _onError()),
    ];
  }

  /// The id of the subtitle file the user picked.
  static const fileSubtitleId = 'file';

  final ScreenDataSource _screen;
  late final Player _player;
  late final VideoController controller;
  late final List<StreamSubscription<Object?>> _subscriptions;
  final _playback = StreamController<VideoPlayback>.broadcast();

  List<AudioTrack> _audioTracks = const [];
  List<SubtitleTrack> _ownSubtitles = const [];
  SubtitleFile? _subtitleFile;
  String? _audioId;
  String? _subtitleId;
  bool _tracksKnown = false;
  bool _hasFailed = false;
  bool _isClosed = false;
  bool? _buttonsShowPlaying;
  Future<void>? _session;

  Stream<VideoPlayback> watchPlayback() async* {
    yield _snapshot();
    yield* _playback.stream;
  }

  Stream<VideoPosition> watchPosition() async* {
    VideoPosition at(Duration position) =>
        VideoPosition(position: position, duration: _player.state.duration);
    yield at(_player.state.position);
    yield* _player.stream.position.map(at);
  }

  Future<void> open(int videoId, Duration from, SubtitleFile? subtitle) async {
    _subtitleFile = subtitle;
    await _takeAudio();
    // The screen can close while the sound is being set up.
    if (_isClosed) return;
    await _player.open(
      Media('content://media/external/video/media/$videoId', start: from),
    );
  }

  Future<void> play() async {
    await _takeAudio();
    if (_isClosed) return;
    if (_isAtEnd) await _player.seek(Duration.zero);
    await _player.play();
  }

  Future<void> pause() async {
    if (!_isClosed) await _player.pause();
  }

  Future<void> seekTo(Duration position) => _player.seek(position);

  Future<void> setSpeed(double speed) => _player.setRate(speed);

  Future<void> selectAudio(String trackId) async {
    await _player.setAudioTrack(
      _audioTracks.firstWhere((track) => track.id == trackId),
    );
    _audioId = trackId;
    _publish();
  }

  Future<void> selectSubtitle(String? trackId) async {
    if (_isClosed) return;
    final file = _subtitleFile;
    if (trackId == fileSubtitleId && file != null) {
      await _player.setSubtitleTrack(
        SubtitleTrack.data(file.text, title: file.name),
      );
    } else {
      await _player.setSubtitleTrack(
        trackId == null
            ? SubtitleTrack.no()
            : _ownSubtitles.firstWhere((track) => track.id == trackId),
      );
    }
    _subtitleId = trackId;
    _publish();
  }

  Future<void> addSubtitle(SubtitleFile file) {
    _subtitleFile = file;
    return selectSubtitle(fileSubtitleId);
  }

  Future<void> dispose() async {
    _isClosed = true;
    final wasPlaying = _player.state.playing;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _playback.close();
    await _player.dispose();
    await _screen.releaseButtons();
    // Lets another app's sound come back.
    if (wasPlaying) await (await AudioSession.instance).setActive(false);
  }

  /// Other apps pause their sound, as they do for music.
  Future<void> _takeAudio() async {
    await (_session ??= _prepareSession());
    await (await AudioSession.instance).setActive(true);
  }

  Future<void> _prepareSession() async {
    final session = await AudioSession.instance;
    // The music player uses the same setup, so either may come first.
    if (!session.isConfigured) {
      await session.configure(const AudioSessionConfiguration.music());
    }
    if (_isClosed) return;
    _subscriptions
      ..add(session.becomingNoisyEventStream.listen((_) => pause()))
      ..add(session.interruptionEventStream.listen(_onInterruption));
  }

  /// A call covers the video, so it waits for the user to come back to it.
  void _onInterruption(AudioInterruptionEvent event) {
    if (event.begin && event.type != AudioInterruptionType.duck) {
      unawaited(pause());
    }
  }

  /// The first real list holds the tracks inside the file. Later lists can also
  /// hold the picked subtitle file, which is shown separately.
  void _onTracks(Tracks tracks) {
    bool isReal(String id) => id != 'auto' && id != 'no';
    final audio = tracks.audio.where((track) => isReal(track.id)).toList();
    final hasVideo = tracks.video.any((track) => isReal(track.id));
    if (_tracksKnown || (audio.isEmpty && !hasVideo)) return;
    _tracksKnown = true;
    _audioTracks = audio;
    _audioId =
        (audio.where((track) => track.isDefault ?? false).firstOrNull ??
                audio.firstOrNull)
            ?.id;
    _ownSubtitles = [
      for (final track in tracks.subtitle)
        if (isReal(track.id)) track,
    ];
    final first = _subtitleFile != null
        ? fileSubtitleId
        : _ownSubtitles
              .where((track) => track.isDefault ?? false)
              .firstOrNull
              ?.id;
    unawaited(selectSubtitle(first).catchError((Object _) {}));
  }

  /// Skipping to the end doesn't count as completed for `media_kit`.
  bool get _isAtEnd {
    final PlayerState(:completed, :playing, :position, :duration) =
        _player.state;
    return completed ||
        (!playing &&
            duration > Duration.zero &&
            duration - position < const Duration(milliseconds: 300));
  }

  void _onError() {
    _hasFailed = true;
    _publish();
  }

  /// Many errors are harmless, such as one bad frame. Only a file that never
  /// got as far as having a length is broken.
  bool get _isBroken => _hasFailed && _player.state.duration == Duration.zero;

  void _publish() {
    if (_playback.isClosed) return;
    final now = _snapshot();
    _playback.add(now);
    if (now.isPlaying == _buttonsShowPlaying) return;
    _buttonsShowPlaying = now.isPlaying;
    unawaited(
      _screen
          .takeButtons(isPlaying: now.isPlaying, onPlay: play, onPause: pause)
          .catchError((Object _) {}),
    );
  }

  static MediaTrack _toEntity(String id, String? title, String? language) =>
      MediaTrack(id: id, title: title, language: language);

  VideoPlayback _snapshot() {
    final state = _player.state;
    final file = _subtitleFile;
    return VideoPlayback(
      isPlaying: state.playing && !state.completed && !_isBroken,
      isLoading: state.buffering && !_isBroken,
      isFinished: _isAtEnd,
      isBroken: _isBroken,
      width: state.width ?? 0,
      height: state.height ?? 0,
      speed: state.rate,
      audioTracks: [
        for (final track in _audioTracks)
          _toEntity(track.id, track.title, track.language),
      ],
      audioId: _audioId,
      subtitles: [
        for (final track in _ownSubtitles)
          _toEntity(track.id, track.title, track.language),
        if (file != null) MediaTrack(id: fileSubtitleId, title: file.name),
      ],
      subtitleId: _subtitleId,
    );
  }
}
