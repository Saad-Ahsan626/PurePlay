import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/player_repository.dart';

class PausePlayback extends UseCaseWithoutParams<Unit> {
  const PausePlayback(this._repository);

  final PlayerRepository _repository;

  @override
  ResultFuture<Unit> call() => _repository.pause();
}
