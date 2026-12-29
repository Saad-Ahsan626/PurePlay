import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/playlist.dart';
import '../repositories/saved_lists_repository.dart';

class GetPlaylists extends UseCaseWithoutParams<List<Playlist>> {
  const GetPlaylists(this._repository);

  final SavedListsRepository _repository;

  @override
  ResultFuture<List<Playlist>> call() => _repository.getPlaylists();
}
