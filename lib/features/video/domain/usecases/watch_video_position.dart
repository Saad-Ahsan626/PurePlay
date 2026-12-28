import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/video_playback.dart';
import '../repositories/video_player_repository.dart';

class WatchVideoPosition extends StreamUseCaseWithoutParams<VideoPosition> {
  const WatchVideoPosition(this._repository);

  final VideoPlayerRepository _repository;

  @override
  ResultStream<VideoPosition> call() => _repository.watchPosition();
}
