import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/storage/json_file.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/watched_video.dart';
import '../../domain/repositories/watch_history_repository.dart';

class WatchHistoryRepositoryImpl implements WatchHistoryRepository {
  WatchHistoryRepositoryImpl(this._file);

  final JsonFile _file;
  Future<void> _lastWrite = Future.value();

  @override
  ResultFuture<Map<int, WatchedVideo>> getHistory() async {
    try {
      final saved = await _file.read() as List<Object?>? ?? const [];
      return Right({
        for (final row in saved.cast<Map<String, Object?>>())
          row['videoId']! as int: WatchedVideo(
            position: Duration(milliseconds: row['positionMs']! as int),
            duration: Duration(milliseconds: row['durationMs']! as int),
          ),
      });
    } on Object {
      return const Left(StorageFailure('Watched videos could not be read'));
    }
  }

  @override
  ResultFuture<Unit> saveHistory(Map<int, WatchedVideo> history) async {
    // One after another, so an older save never lands last.
    final write = _lastWrite.then(
      (_) => _file.write([
        for (final MapEntry(key: videoId, value: watched) in history.entries)
          {
            'videoId': videoId,
            'positionMs': watched.position.inMilliseconds,
            'durationMs': watched.duration.inMilliseconds,
          },
      ]),
    );
    _lastWrite = write.catchError((Object _) {});
    try {
      await write;
      return const Right(unit);
    } on Exception {
      return const Left(StorageFailure('Your place could not be saved'));
    }
  }
}
