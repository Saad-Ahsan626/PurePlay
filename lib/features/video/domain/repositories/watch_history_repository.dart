import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';
import '../entities/watched_video.dart';

abstract interface class WatchHistoryRepository {
  /// By video id.
  ResultFuture<Map<int, WatchedVideo>> getHistory();

  ResultFuture<Unit> saveHistory(Map<int, WatchedVideo> history);
}
