import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/player_repository.dart';

class SkipToSong extends UseCaseWithParams<Unit, SkipToSongParams> {
  const SkipToSong(this._repository);

  final PlayerRepository _repository;

  @override
  ResultFuture<Unit> call(SkipToSongParams params) =>
      _repository.skipTo(params.songId);
}

class SkipToSongParams {
  const SkipToSongParams({required this.songId});

  final int songId;
}
