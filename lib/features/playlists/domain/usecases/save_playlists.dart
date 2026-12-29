import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/playlist.dart';
import '../repositories/saved_lists_repository.dart';

class SavePlaylists extends UseCaseWithParams<Unit, SavePlaylistsParams> {
  const SavePlaylists(this._repository);

  final SavedListsRepository _repository;

  @override
  ResultFuture<Unit> call(SavePlaylistsParams params) =>
      _repository.savePlaylists(params.playlists);
}

class SavePlaylistsParams {
  const SavePlaylistsParams({required this.playlists});

  final List<Playlist> playlists;
}
