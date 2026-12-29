import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/equaliser.dart';
import '../repositories/equaliser_repository.dart';

class GetEqualiser extends UseCaseWithoutParams<Equaliser> {
  const GetEqualiser(this._repository);

  final EqualiserRepository _repository;

  @override
  ResultFuture<Equaliser> call() => _repository.getEqualiser();
}
