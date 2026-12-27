import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/player_repository.dart';

class SkipPrevious extends UseCaseWithoutParams<Unit> {
  const SkipPrevious(this._repository);

  final PlayerRepository _repository;

  @override
  ResultFuture<Unit> call() => _repository.skipPrevious();
}
