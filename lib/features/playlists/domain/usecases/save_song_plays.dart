import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/song_plays.dart';
import '../repositories/saved_lists_repository.dart';

class SaveSongPlays extends UseCaseWithParams<Unit, SaveSongPlaysParams> {
  const SaveSongPlays(this._repository);

  final SavedListsRepository _repository;

  @override
  ResultFuture<Unit> call(SaveSongPlaysParams params) =>
      _repository.saveSongPlays(params.plays);
}

class SaveSongPlaysParams {
  const SaveSongPlaysParams({required this.plays});

  final List<SongPlays> plays;
}
