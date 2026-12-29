import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/equaliser.dart';
import '../repositories/equaliser_repository.dart';

class SetEqualiser extends UseCaseWithParams<Unit, SetEqualiserParams> {
  const SetEqualiser(this._repository);

  final EqualiserRepository _repository;

  @override
  ResultFuture<Unit> call(SetEqualiserParams params) =>
      _repository.setEqualiser(params.equaliser);
}

class SetEqualiserParams {
  const SetEqualiserParams({required this.equaliser});

  final Equaliser equaliser;
}
