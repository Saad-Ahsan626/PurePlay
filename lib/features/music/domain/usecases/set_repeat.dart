import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/playback.dart';
import '../repositories/player_repository.dart';

class SetRepeat extends UseCaseWithParams<Unit, SetRepeatParams> {
  const SetRepeat(this._repository);

  final PlayerRepository _repository;

  @override
  ResultFuture<Unit> call(SetRepeatParams params) =>
      _repository.setRepeat(params.repeat);
}

class SetRepeatParams {
  const SetRepeatParams({required this.repeat});

  final RepeatSetting repeat;
}
