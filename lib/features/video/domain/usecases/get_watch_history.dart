import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/watched_video.dart';
import '../repositories/watch_history_repository.dart';

class GetWatchHistory extends UseCaseWithoutParams<Map<int, WatchedVideo>> {
  const GetWatchHistory(this._repository);

  final WatchHistoryRepository _repository;

  @override
  ResultFuture<Map<int, WatchedVideo>> call() => _repository.getHistory();
}
