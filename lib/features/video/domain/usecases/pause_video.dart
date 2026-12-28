import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/video_player_repository.dart';

class PauseVideo extends UseCaseWithoutParams<Unit> {
  const PauseVideo(this._repository);

  final VideoPlayerRepository _repository;

  @override
  ResultFuture<Unit> call() => _repository.pause();
}
