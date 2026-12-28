import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/video_player_repository.dart';

class SelectSubtitle extends UseCaseWithParams<Unit, SelectSubtitleParams> {
  const SelectSubtitle(this._repository);

  final VideoPlayerRepository _repository;

  @override
  ResultFuture<Unit> call(SelectSubtitleParams params) =>
      _repository.selectSubtitle(params.trackId);
}

class SelectSubtitleParams {
  const SelectSubtitleParams({required this.trackId});

  /// Null turns subtitles off.
  final String? trackId;
}
