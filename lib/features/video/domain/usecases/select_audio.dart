import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/video_player_repository.dart';

class SelectAudio extends UseCaseWithParams<Unit, SelectAudioParams> {
  const SelectAudio(this._repository);

  final VideoPlayerRepository _repository;

  @override
  ResultFuture<Unit> call(SelectAudioParams params) =>
      _repository.selectAudio(params.trackId);
}

class SelectAudioParams {
  const SelectAudioParams({required this.trackId});

  final String trackId;
}
