import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/song.dart';
import '../repositories/player_repository.dart';

class WatchUnplayable extends StreamUseCaseWithoutParams<Song> {
  const WatchUnplayable(this._repository);

  final PlayerRepository _repository;

  @override
  ResultStream<Song> call() => _repository.watchUnplayable();
}
