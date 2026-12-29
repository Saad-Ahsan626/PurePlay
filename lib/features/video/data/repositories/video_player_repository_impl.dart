import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/files/text_file.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/video_playback.dart';
import '../../domain/repositories/video_player_repository.dart';
import '../datasources/subtitle_data_source.dart';
import '../datasources/video_player_data_source.dart';

class VideoPlayerRepositoryImpl implements VideoPlayerRepository {
  VideoPlayerRepositoryImpl(this._player, this._subtitles);

  final VideoPlayerDataSource _player;
  final SubtitleDataSource _subtitles;
  int? _videoId;

  static const _subtitleEndings = ['.srt', '.vtt', '.ass', '.ssa'];

  @override
  ResultStream<VideoPlayback> watchPlayback() =>
      _player.watchPlayback().map(Right.new);

  @override
  ResultStream<VideoPosition> watchPosition() =>
      _player.watchPosition().map(Right.new);

  @override
  ResultFuture<Unit> open(int videoId, {required Duration from}) =>
      _run(() async {
        _videoId = videoId;
        await _player.open(videoId, from, await _subtitles.read(videoId));
      });

  @override
  ResultFuture<Unit> play() => _run(_player.play);

  @override
  ResultFuture<Unit> pause() => _run(_player.pause);

  @override
  ResultFuture<Unit> seekTo(Duration position) =>
      _run(() => _player.seekTo(position));

  @override
  ResultFuture<Unit> setSpeed(double speed) =>
      _run(() => _player.setSpeed(speed));

  @override
  ResultFuture<Unit> selectAudio(String trackId) =>
      _run(() => _player.selectAudio(trackId));

  @override
  ResultFuture<Unit> selectSubtitle(String? trackId) =>
      _run(() => _player.selectSubtitle(trackId));

  @override
  ResultFuture<bool> addSubtitle() async {
    final picked = await guardMedia(
      pickTextFile,
      message: 'This subtitle file could not be read',
    );
    return picked.fold(Left.new, (file) async {
      if (file == null) return const Right(false);
      if (!file.endsWithAny(_subtitleEndings)) {
        return const Left(MediaFailure('Choose an SRT subtitle file'));
      }
      return guardMedia(() async {
        await _player.addSubtitle(file);
        final videoId = _videoId;
        if (videoId != null) await _subtitles.save(videoId, file);
        return true;
      }, message: 'This subtitle file could not be used');
    });
  }

  ResultFuture<Unit> _run(Future<void> Function() action) =>
      guardMedia(() async {
        await action();
        return unit;
      }, message: 'The player could not do that');
}
