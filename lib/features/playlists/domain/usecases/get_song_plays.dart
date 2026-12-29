import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/song_plays.dart';
import '../repositories/saved_lists_repository.dart';

class GetSongPlays extends UseCaseWithoutParams<List<SongPlays>> {
  const GetSongPlays(this._repository);

  final SavedListsRepository _repository;

  @override
  ResultFuture<List<SongPlays>> call() => _repository.getSongPlays();
}
