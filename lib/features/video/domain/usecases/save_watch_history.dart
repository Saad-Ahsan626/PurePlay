import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/watched_video.dart';
import '../repositories/watch_history_repository.dart';

class SaveWatchHistory extends UseCaseWithParams<Unit, SaveWatchHistoryParams> {
  const SaveWatchHistory(this._repository);

  final WatchHistoryRepository _repository;

  @override
  ResultFuture<Unit> call(SaveWatchHistoryParams params) =>
      _repository.saveHistory(params.history);
}

class SaveWatchHistoryParams {
  const SaveWatchHistoryParams({required this.history});

  final Map<int, WatchedVideo> history;
}
