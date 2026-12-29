import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/screen_repository.dart';

class WatchSmallWindow extends StreamUseCaseWithoutParams<bool> {
  const WatchSmallWindow(this._repository);

  final ScreenRepository _repository;

  @override
  ResultStream<bool> call() => _repository.watchSmallWindow();
}
