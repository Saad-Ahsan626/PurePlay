import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/video_player_repository.dart';

class AddSubtitle extends UseCaseWithoutParams<bool> {
  const AddSubtitle(this._repository);

  final VideoPlayerRepository _repository;

  @override
  ResultFuture<bool> call() => _repository.addSubtitle();
}
