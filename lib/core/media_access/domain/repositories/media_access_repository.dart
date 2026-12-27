import 'package:fpdart/fpdart.dart';

import '../../../utils/typedefs.dart';
import '../entities/library_access.dart';

abstract interface class MediaAccessRepository {
  ResultFuture<LibraryAccess> check();

  /// Asks for [kinds] and returns the access for both kinds afterwards.
  ResultFuture<LibraryAccess> request(Set<MediaKind> kinds);

  ResultFuture<Unit> openSettings();
}
