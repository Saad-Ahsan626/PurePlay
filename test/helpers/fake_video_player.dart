import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/core/utils/typedefs.dart';
import 'package:pureplay/features/video/domain/entities/video_playback.dart';
import 'package:pureplay/features/video/domain/entities/watched_video.dart';
import 'package:pureplay/features/video/domain/repositories/screen_repository.dart';
import 'package:pureplay/features/video/domain/repositories/video_player_repository.dart';
import 'package:pureplay/features/video/domain/repositories/watch_history_repository.dart';

class FakeVideoPlayer implements VideoPlayerRepository {
  FakeVideoPlayer({this.isBroken = false, this.isWide = true});

  final bool isBroken;
  final bool isWide;
  VideoPlayback now = const VideoPlayback();
  Duration? openedFrom;
  bool isLoading = false;
  final seeks = <Duration>[];
  Either<Failure, bool> picked = const Right(true);
  final _playback = StreamController<VideoPlayback>.broadcast();
  final _position = StreamController<VideoPosition>.broadcast();

  void at(int seconds) => _position.add(
    VideoPosition(
      position: Duration(seconds: seconds),
      duration: const Duration(seconds: 134),
    ),
  );

  ResultFuture<Unit> _set({
    bool? isPlaying,
    bool isFinished = false,
    double? speed,
    String? audioId,
    String? Function()? subtitleId,
  }) async {
    now = VideoPlayback(
      isPlaying: isPlaying ?? now.isPlaying,
      isLoading: isLoading,
      isFinished: isFinished,
      isBroken: isBroken,
      width: isWide ? 1280 : 720,
      height: isWide ? 720 : 1280,
      speed: speed ?? now.speed,
      audioTracks: const [
        MediaTrack(id: '1', language: 'eng'),
        MediaTrack(id: '2', language: 'urd', title: 'Commentary'),
      ],
      audioId: audioId ?? now.audioId ?? '1',
      subtitles: const [MediaTrack(id: '1')],
      subtitleId: subtitleId == null ? now.subtitleId : subtitleId(),
    );
    _playback.add(now);
    return const Right(unit);
  }

  Future<void> load() {
    isLoading = false;
    return _set();
  }

  Future<void> finish() => _set(isPlaying: false, isFinished: true);

  @override
  ResultStream<VideoPlayback> watchPlayback() =>
      _playback.stream.map(Right.new);

  @override
  ResultStream<VideoPosition> watchPosition() =>
      _position.stream.map(Right.new);

  @override
  ResultFuture<Unit> open(int videoId, {required Duration from}) {
    openedFrom = from;
    return _set(isPlaying: !isBroken);
  }

  @override
  ResultFuture<Unit> play() => _set(isPlaying: true);

  @override
  ResultFuture<Unit> pause() => _set(isPlaying: false);

  @override
  ResultFuture<Unit> seekTo(Duration position) async {
    seeks.add(position);
    return const Right(unit);
  }

  @override
  ResultFuture<Unit> setSpeed(double speed) => _set(speed: speed);

  @override
  ResultFuture<Unit> selectAudio(String trackId) => _set(audioId: trackId);

  @override
  ResultFuture<Unit> selectSubtitle(String? trackId) =>
      _set(subtitleId: () => trackId);

  @override
  ResultFuture<bool> addSubtitle() async => picked;
}

class FakeScreen implements ScreenRepository {
  final levels = {ScreenLevel.brightness: 0.5, ScreenLevel.volume: 0.5};
  int resets = 0;
  bool allowsSmallWindow = true;
  ({int width, int height, bool whenLeaving})? window;
  final small = StreamController<bool>.broadcast();

  @override
  ResultStream<bool> watchSmallWindow() => small.stream.map(Right.new);

  @override
  ResultFuture<Unit> setSmallWindow({
    required int width,
    required int height,
    required bool whenLeaving,
  }) async {
    window = (width: width, height: height, whenLeaving: whenLeaving);
    return const Right(unit);
  }

  @override
  ResultFuture<Unit> openSmallWindow() async {
    if (!allowsSmallWindow) return const Left(MediaFailure('Not allowed'));
    small.add(true);
    return const Right(unit);
  }

  @override
  ResultFuture<double> getLevel(ScreenLevel level) async =>
      Right(levels[level]!);

  @override
  ResultFuture<Unit> setLevel(ScreenLevel level, double value) async {
    levels[level] = value;
    return const Right(unit);
  }

  @override
  ResultFuture<Unit> resetBrightness() async {
    resets++;
    return const Right(unit);
  }
}

class FakeHistory implements WatchHistoryRepository {
  FakeHistory([this.saved = const {}]);

  Map<int, WatchedVideo> saved;

  @override
  ResultFuture<Map<int, WatchedVideo>> getHistory() async => Right(saved);

  @override
  ResultFuture<Unit> saveHistory(Map<int, WatchedVideo> history) async {
    saved = history;
    return const Right(unit);
  }
}
