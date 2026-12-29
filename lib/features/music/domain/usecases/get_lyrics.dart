import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/lyrics.dart';
import '../repositories/lyrics_repository.dart';

class GetLyrics extends UseCaseWithParams<Option<Lyrics>, GetLyricsParams> {
  const GetLyrics(this._repository);

  final LyricsRepository _repository;

  @override
  ResultFuture<Option<Lyrics>> call(GetLyricsParams params) =>
      _repository.getLyrics(songId: params.songId, title: params.title);
}

class GetLyricsParams {
  const GetLyricsParams({required this.songId, required this.title});

  final int songId;
  final String title;

  @override
  bool operator ==(Object other) =>
      other is GetLyricsParams &&
      other.songId == songId &&
      other.title == title;

  @override
  int get hashCode => Object.hash(songId, title);
}
