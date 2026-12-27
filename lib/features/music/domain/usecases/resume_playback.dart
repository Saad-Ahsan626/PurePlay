import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/player_repository.dart';

class ResumePlayback extends UseCaseWithoutParams<Unit> {
  const ResumePlayback(this._repository);

  final PlayerRepository _repository;

  @override
  ResultFuture<Unit> call() => _repository.resume();
}
