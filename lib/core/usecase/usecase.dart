import '../utils/typedefs.dart';

abstract class UseCaseWithParams<T, Params> {
  const UseCaseWithParams();

  ResultFuture<T> call(Params params);
}

abstract class UseCaseWithoutParams<T> {
  const UseCaseWithoutParams();

  ResultFuture<T> call();
}

/// For values that keep changing, such as the playback position.
abstract class StreamUseCaseWithoutParams<T> {
  const StreamUseCaseWithoutParams();

  ResultStream<T> call();
}
