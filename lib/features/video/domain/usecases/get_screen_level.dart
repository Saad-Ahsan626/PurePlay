import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/screen_repository.dart';

class GetScreenLevel extends UseCaseWithParams<double, GetScreenLevelParams> {
  const GetScreenLevel(this._repository);

  final ScreenRepository _repository;

  @override
  ResultFuture<double> call(GetScreenLevelParams params) =>
      _repository.getLevel(params.level);
}

class GetScreenLevelParams {
  const GetScreenLevelParams({required this.level});

  final ScreenLevel level;
}
