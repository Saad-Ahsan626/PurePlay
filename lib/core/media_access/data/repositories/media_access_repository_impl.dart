import 'package:fpdart/fpdart.dart';

import '../../../error/failures.dart';
import '../../../error/guard.dart';
import '../../../utils/typedefs.dart';
import '../../domain/entities/library_access.dart';
import '../../domain/repositories/media_access_repository.dart';
import '../datasources/media_access_data_source.dart';

class MediaAccessRepositoryImpl implements MediaAccessRepository {
  const MediaAccessRepositoryImpl(this._source);

  final MediaAccessDataSource _source;

  @override
  ResultFuture<LibraryAccess> check() =>
      guardMedia(_source.check, message: 'Access could not be checked');

  @override
  ResultFuture<LibraryAccess> request(Set<MediaKind> kinds) => guardMedia(
    () => _source.request(kinds),
    message: 'Access could not be requested',
  );

  @override
  ResultFuture<Unit> openSettings() async {
    const message = 'Settings could not be opened';
    final opened = await guardMedia(_source.openSettings, message: message);
    return opened.flatMap(
      (ok) => ok ? const Right(unit) : const Left(MediaFailure(message)),
    );
  }
}
