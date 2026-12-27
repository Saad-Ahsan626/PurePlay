import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/player_repository.dart';

class RemoveFromQueue extends UseCaseWithParams<Unit, RemoveFromQueueParams> {
  const RemoveFromQueue(this._repository);

  final PlayerRepository _repository;

  @override
  ResultFuture<Unit> call(RemoveFromQueueParams params) =>
      _repository.removeFromQueue(params.songId);
}

class RemoveFromQueueParams {
  const RemoveFromQueueParams({required this.songId});

  final int songId;
}
