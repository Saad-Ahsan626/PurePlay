import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/video_player_repository.dart';

class OpenVideo extends UseCaseWithParams<Unit, OpenVideoParams> {
  const OpenVideo(this._repository);

  final VideoPlayerRepository _repository;

  @override
  ResultFuture<Unit> call(OpenVideoParams params) =>
      _repository.open(params.videoId, from: params.from);
}

class OpenVideoParams {
  const OpenVideoParams({required this.videoId, required this.from});

  final int videoId;
  final Duration from;
}
