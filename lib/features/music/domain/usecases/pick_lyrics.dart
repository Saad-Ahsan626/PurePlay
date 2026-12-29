import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/lyrics_repository.dart';

class PickLyrics extends UseCaseWithParams<bool, PickLyricsParams> {
  const PickLyrics(this._repository);

  final LyricsRepository _repository;

  @override
  ResultFuture<bool> call(PickLyricsParams params) =>
      _repository.pickLyrics(songId: params.songId);
}

class PickLyricsParams {
  const PickLyricsParams({required this.songId});

  final int songId;
}
