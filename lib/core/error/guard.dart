import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';

import '../utils/typedefs.dart';
import 'failures.dart';

/// Runs a data source call and turns what it throws into a [Failure].
/// Only repository implementations use this.
ResultFuture<T> guardMedia<T>(
  Future<T> Function() action, {
  required String message,
}) async {
  try {
    return Right(await action());
  } on PlatformException catch (e) {
    return Left(
      e.code == 'permission'
          ? PermissionFailure(message)
          : MediaFailure(message),
    );
  } on Exception {
    return Left(MediaFailure(message));
  }
}
