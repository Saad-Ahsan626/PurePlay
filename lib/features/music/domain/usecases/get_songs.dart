import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/song.dart';
import '../repositories/music_repository.dart';

class GetSongs extends UseCaseWithoutParams<List<Song>> {
  const GetSongs(this._repository);

  final MusicRepository _repository;

  @override
  ResultFuture<List<Song>> call() => _repository.getSongs();
}
