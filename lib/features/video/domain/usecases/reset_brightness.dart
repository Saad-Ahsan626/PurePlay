import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/screen_repository.dart';

class ResetBrightness extends UseCaseWithoutParams<Unit> {
  const ResetBrightness(this._repository);

  final ScreenRepository _repository;

  @override
  ResultFuture<Unit> call() => _repository.resetBrightness();
}
