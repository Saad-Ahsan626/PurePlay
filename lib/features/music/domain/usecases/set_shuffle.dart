import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/player_repository.dart';

class SetShuffle extends UseCaseWithParams<Unit, SetShuffleParams> {
  const SetShuffle(this._repository);

  final PlayerRepository _repository;

  @override
  ResultFuture<Unit> call(SetShuffleParams params) =>
      _repository.setShuffle(enabled: params.enabled);
}

class SetShuffleParams {
  const SetShuffleParams({required this.enabled});

  final bool enabled;
}
