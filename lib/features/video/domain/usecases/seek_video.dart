import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/video_player_repository.dart';

class SeekVideo extends UseCaseWithParams<Unit, SeekVideoParams> {
  const SeekVideo(this._repository);

  final VideoPlayerRepository _repository;

  @override
  ResultFuture<Unit> call(SeekVideoParams params) =>
      _repository.seekTo(params.position);
}

class SeekVideoParams {
  const SeekVideoParams({required this.position});

  final Duration position;
}
