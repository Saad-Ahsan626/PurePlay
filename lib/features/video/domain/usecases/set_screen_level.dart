import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/screen_repository.dart';

class SetScreenLevel extends UseCaseWithParams<Unit, SetScreenLevelParams> {
  const SetScreenLevel(this._repository);

  final ScreenRepository _repository;

  @override
  ResultFuture<Unit> call(SetScreenLevelParams params) =>
      _repository.setLevel(params.level, params.value);
}

class SetScreenLevelParams {
  const SetScreenLevelParams({required this.level, required this.value});

  final ScreenLevel level;
  final double value;
}
