/// Every expected error in the app. Repositories return these as a `Left`.
sealed class Failure implements Exception {
  const Failure(this.message);

  final String message;
}

final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

final class MediaFailure extends Failure {
  const MediaFailure(super.message);
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}
