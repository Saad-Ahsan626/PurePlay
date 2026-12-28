import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/video_player_repository.dart';

class PlayVideo extends UseCaseWithoutParams<Unit> {
  const PlayVideo(this._repository);

  final VideoPlayerRepository _repository;

  @override
  ResultFuture<Unit> call() => _repository.play();
}
