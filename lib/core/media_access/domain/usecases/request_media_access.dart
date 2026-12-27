import '../../../usecase/usecase.dart';
import '../../../utils/typedefs.dart';
import '../entities/library_access.dart';
import '../repositories/media_access_repository.dart';

class RequestMediaAccess
    extends UseCaseWithParams<LibraryAccess, RequestMediaAccessParams> {
  const RequestMediaAccess(this._repository);

  final MediaAccessRepository _repository;

  @override
  ResultFuture<LibraryAccess> call(RequestMediaAccessParams params) =>
      _repository.request(params.kinds);
}

class RequestMediaAccessParams {
  const RequestMediaAccessParams({required this.kinds});

  final Set<MediaKind> kinds;
}
