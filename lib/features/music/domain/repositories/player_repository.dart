import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';
import '../entities/playback.dart';
import '../entities/song.dart';

abstract interface class PlayerRepository {
  ResultStream<Playback> watchPlayback();

  ResultStream<PlaybackPosition> watchPosition();

  /// Songs that were skipped because they can't be played.
  ResultStream<Song> watchUnplayable();

  ResultFuture<Unit> playSongs(List<Song> songs, {required int startIndex});

  ResultFuture<Unit> resume();

  ResultFuture<Unit> pause();

  ResultFuture<Unit> skipNext();

  /// Restarts the song when it is past its first seconds.
  ResultFuture<Unit> skipPrevious();

  ResultFuture<Unit> skipTo(int songId);

  ResultFuture<Unit> removeFromQueue(int songId);

  ResultFuture<Unit> seekTo(Duration position);

  ResultFuture<Unit> setShuffle({required bool enabled});

  ResultFuture<Unit> setRepeat(RepeatSetting repeat);
}
