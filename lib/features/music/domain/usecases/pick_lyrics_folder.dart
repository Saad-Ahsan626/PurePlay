import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/lyrics_repository.dart';

class PickLyricsFolder extends UseCaseWithoutParams<bool> {
  const PickLyricsFolder(this._repository);

  final LyricsRepository _repository;

  @override
  ResultFuture<bool> call() => _repository.pickFolder();
}
