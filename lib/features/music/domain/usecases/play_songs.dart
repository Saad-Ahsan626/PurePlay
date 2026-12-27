import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/song.dart';
import '../repositories/player_repository.dart';

class PlaySongs extends UseCaseWithParams<Unit, PlaySongsParams> {
  const PlaySongs(this._repository);

  final PlayerRepository _repository;

  @override
  ResultFuture<Unit> call(PlaySongsParams params) =>
      _repository.playSongs(params.songs, startIndex: params.startIndex);
}

class PlaySongsParams {
  const PlaySongsParams({required this.songs, required this.startIndex});

  final List<Song> songs;
  final int startIndex;
}
