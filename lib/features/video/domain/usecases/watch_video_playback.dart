import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/video_playback.dart';
import '../repositories/video_player_repository.dart';

class WatchVideoPlayback extends StreamUseCaseWithoutParams<VideoPlayback> {
  const WatchVideoPlayback(this._repository);

  final VideoPlayerRepository _repository;

  @override
  ResultStream<VideoPlayback> call() => _repository.watchPlayback();
}
