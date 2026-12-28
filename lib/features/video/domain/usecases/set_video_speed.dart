import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/video_player_repository.dart';

class SetVideoSpeed extends UseCaseWithParams<Unit, SetVideoSpeedParams> {
  const SetVideoSpeed(this._repository);

  final VideoPlayerRepository _repository;

  @override
  ResultFuture<Unit> call(SetVideoSpeedParams params) =>
      _repository.setSpeed(params.speed);
}

class SetVideoSpeedParams {
  const SetVideoSpeedParams({required this.speed});

  final double speed;
}
