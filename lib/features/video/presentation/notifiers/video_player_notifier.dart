import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/playback/playing_now.dart';
import '../../../../core/settings/presentation/notifiers/settings_notifier.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/typedefs.dart';
import '../../di/video_player_providers.dart';
import '../../domain/entities/video.dart';
import '../../domain/entities/video_playback.dart';
import '../../domain/entities/watched_video.dart';
import '../../domain/usecases/open_video.dart';
import '../../domain/usecases/seek_video.dart';
import '../../domain/usecases/select_audio.dart';
import '../../domain/usecases/select_subtitle.dart';
import '../../domain/usecases/set_small_window.dart';
import '../../domain/usecases/set_video_speed.dart';
import 'video_view_notifier.dart';
import 'watch_history_notifier.dart';

/// The open video. It closes when its screen does.
final videoPlayerProvider =
    NotifierProvider.autoDispose<VideoPlayerNotifier, VideoPlayback>(
      VideoPlayerNotifier.new,
    );

/// Changes many times a second, so only the seek bar may watch it.
final videoPositionProvider = StreamProvider.autoDispose<VideoPosition>(
  (ref) => ref
      .watch(watchVideoPositionProvider)
      .call()
      .map(
        (result) =>
            result.fold((failure) => throw failure, (position) => position),
      ),
);

class VideoPlayerNotifier extends Notifier<VideoPlayback> {
  static const _saveEvery = Duration(seconds: 5);

  Video? _video;
  VideoPosition _now = VideoPosition.zero;
  Duration _saved = Duration.zero;
  Duration _from = Duration.zero;
  bool _hasStarted = false;

  @override
  VideoPlayback build() {
    final playback = ref
        .watch(watchVideoPlaybackProvider)
        .call()
        .listen(
          (result) =>
              result.fold((failure) => _view.say(failure.message), _update),
        );
    final position = ref
        .watch(watchVideoPositionProvider)
        .call()
        .listen((result) => result.match((_) {}, _onPosition));
    final resetBrightness = ref.watch(resetBrightnessProvider);
    ref
      ..listen(playingNowProvider, (_, player) {
        if (player != PlayingNow.video && state.isPlaying) togglePlay();
      })
      ..listen(settingsProvider, (_, _) => _shapeSmallWindow())
      ..onDispose(playback.cancel)
      ..onDispose(position.cancel)
      ..onDispose(resetBrightness.call);
    return const VideoPlayback();
  }

  VideoViewNotifier get _view => ref.read(videoViewProvider.notifier);

  /// Continues from the last time, or from [from] when it is given.
  Future<void> open(Video video, {Duration? from}) async {
    // Said first, so music has stopped before the video makes a sound.
    ref.read(playingNowProvider.notifier).started(PlayingNow.video);
    final history = await ref.read(watchHistoryProvider.future);
    if (!ref.mounted) return;
    final start = from ?? history[video.id]?.position ?? Duration.zero;
    _saved = _from = start;
    _video = video;
    await _run(
      ref
          .read(openVideoProvider)
          .call(OpenVideoParams(videoId: video.id, from: start)),
    );
  }

  Future<void> togglePlay() {
    if (state.isPlaying) return _run(ref.read(pauseVideoProvider).call());
    return _run(ref.read(playVideoProvider).call());
  }

  Future<void> seekTo(Duration position) {
    final end = _now.duration;
    final target = position < Duration.zero
        ? Duration.zero
        : (position > end ? end : position);
    // Kept at once, so quick double taps add up.
    _now = VideoPosition(position: target, duration: end);
    return _run(
      ref.read(seekVideoProvider).call(SeekVideoParams(position: target)),
    );
  }

  Future<void> skip(Duration by) {
    if (_now.duration == Duration.zero) return Future.value();
    _view.show(
      VideoHint(
        by.isNegative ? VideoHintKind.back : VideoHintKind.forward,
        text: '${by.inSeconds.abs()} seconds',
      ),
    );
    return seekTo(_now.position + by);
  }

  Future<void> setSpeed(double speed) => _run(
    ref.read(setVideoSpeedProvider).call(SetVideoSpeedParams(speed: speed)),
  );

  Future<void> selectAudio(String trackId) => _run(
    ref.read(selectAudioProvider).call(SelectAudioParams(trackId: trackId)),
  );

  Future<void> selectSubtitle(String? trackId) => _run(
    ref
        .read(selectSubtitleProvider)
        .call(SelectSubtitleParams(trackId: trackId)),
  );

  Future<void> addSubtitle() async {
    final wasPlaying = state.isPlaying;
    final result = await ref.read(addSubtitleProvider).call();
    if (!ref.mounted) return;
    result.match(
      (failure) => _view.say(failure.message),
      (isAdded) => isAdded ? _view.say('Subtitles added') : null,
    );
    // Android's file picker covers the player, which pauses it.
    if (wasPlaying && !state.isPlaying) await togglePlay();
  }

  /// Remembers this place for next time.
  Future<void> savePlace() async {
    final video = _video;
    if (video == null || _now.duration == Duration.zero) return;
    _saved = _now.position;
    await ref
        .read(watchHistoryProvider.notifier)
        .record(
          video.id,
          WatchedVideo(position: _now.position, duration: _now.duration),
        );
  }

  void _update(VideoPlayback now) {
    final before = state;
    state = now;
    if (now.hasPicture) {
      _view.suit(isWide: now.isWide);
      if (now.width != before.width || now.height != before.height) {
        _shapeSmallWindow();
      }
    }
    if (!_hasStarted && !now.isLoading && now.hasPicture) _onStarted();
    if (now.isPlaying == before.isPlaying) return;
    // While the file is opening, the controls stay.
    if (_hasStarted || !now.isPlaying) {
      _view.playingChanged(isPlaying: now.isPlaying);
    }
    if (now.isPlaying) {
      ref.read(playingNowProvider.notifier).started(PlayingNow.video);
    } else {
      unawaited(savePlace());
    }
  }

  void _shapeSmallWindow() {
    if (!state.hasPicture) return;
    final keepsVideo = ref.read(settingsProvider).value?.keepsVideo ?? false;
    ref
        .read(setSmallWindowProvider)
        .call(
          SetSmallWindowParams(
            width: state.width,
            height: state.height,
            whenLeaving: keepsVideo,
          ),
        );
  }

  /// A large file can take a while to open, so the controls and the message
  /// only start counting down once there is a picture.
  void _onStarted() {
    _hasStarted = true;
    _view.playingChanged(isPlaying: state.isPlaying);
    if (_from > Duration.zero) {
      _view.say('Continuing from ${formatDuration(_from)}');
    }
  }

  void _onPosition(VideoPosition now) {
    // A file that is still opening reports 0 before it jumps to its place.
    if (now.duration == Duration.zero || state.isLoading) return;
    _now = now;
    if ((now.position - _saved).abs() >= _saveEvery) unawaited(savePlace());
  }

  Future<void> _run(ResultFuture<Unit> action) async {
    final result = await action;
    if (ref.mounted) {
      result.match((failure) => _view.say(failure.message), (_) {});
    }
  }
}
