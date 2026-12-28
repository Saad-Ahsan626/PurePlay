import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';
import '../entities/video_playback.dart';

/// One open video. It is thrown away when its screen closes.
abstract interface class VideoPlayerRepository {
  ResultStream<VideoPlayback> watchPlayback();

  ResultStream<VideoPosition> watchPosition();

  ResultFuture<Unit> open(int videoId, {required Duration from});

  ResultFuture<Unit> play();

  ResultFuture<Unit> pause();

  ResultFuture<Unit> seekTo(Duration position);

  ResultFuture<Unit> setSpeed(double speed);

  ResultFuture<Unit> selectAudio(String trackId);

  /// Null turns subtitles off.
  ResultFuture<Unit> selectSubtitle(String? trackId);

  /// Lets the user pick a subtitle file. False when they picked nothing.
  ResultFuture<bool> addSubtitle();
}
