import '../../../usecase/usecase.dart';
import '../../../utils/typedefs.dart';
import '../entities/library_access.dart';
import '../repositories/media_access_repository.dart';

class CheckMediaAccess extends UseCaseWithoutParams<LibraryAccess> {
  const CheckMediaAccess(this._repository);

  final MediaAccessRepository _repository;

  @override
  ResultFuture<LibraryAccess> call() => _repository.check();
}
