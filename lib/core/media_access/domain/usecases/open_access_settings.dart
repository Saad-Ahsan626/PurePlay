import 'package:fpdart/fpdart.dart';

import '../../../usecase/usecase.dart';
import '../../../utils/typedefs.dart';
import '../repositories/media_access_repository.dart';

class OpenAccessSettings extends UseCaseWithoutParams<Unit> {
  const OpenAccessSettings(this._repository);

  final MediaAccessRepository _repository;

  @override
  ResultFuture<Unit> call() => _repository.openSettings();
}
