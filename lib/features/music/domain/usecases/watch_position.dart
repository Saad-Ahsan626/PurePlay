import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/playback.dart';
import '../repositories/player_repository.dart';

class WatchPosition extends StreamUseCaseWithoutParams<PlaybackPosition> {
  const WatchPosition(this._repository);

  final PlayerRepository _repository;

  @override
  ResultStream<PlaybackPosition> call() => _repository.watchPosition();
}
