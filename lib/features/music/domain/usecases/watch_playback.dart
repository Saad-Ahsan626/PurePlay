import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/playback.dart';
import '../repositories/player_repository.dart';

class WatchPlayback extends StreamUseCaseWithoutParams<Playback> {
  const WatchPlayback(this._repository);

  final PlayerRepository _repository;

  @override
  ResultStream<Playback> call() => _repository.watchPlayback();
}
