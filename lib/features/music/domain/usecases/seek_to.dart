import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/player_repository.dart';

class SeekTo extends UseCaseWithParams<Unit, SeekToParams> {
  const SeekTo(this._repository);

  final PlayerRepository _repository;

  @override
  ResultFuture<Unit> call(SeekToParams params) =>
      _repository.seekTo(params.position);
}

class SeekToParams {
  const SeekToParams({required this.position});

  final Duration position;
}
