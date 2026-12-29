import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/files/text_file.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/lyrics.dart';
import '../../domain/repositories/lyrics_repository.dart';
import '../datasources/lyrics_data_source.dart';
import '../models/lrc_parser.dart';

class LyricsRepositoryImpl implements LyricsRepository {
  const LyricsRepositoryImpl(this._source);

  final LyricsDataSource _source;

  @override
  ResultFuture<Option<Lyrics>> getLyrics({
    required int songId,
    required String title,
  }) => guardMedia(() async {
    final text = await _source.read(songId, title);
    return Option.fromNullable(
      text,
    ).map(parseLrc).filter((lyrics) => lyrics.lines.isNotEmpty);
  }, message: 'The lyrics could not be read');

  @override
  ResultFuture<bool> pickLyrics({required int songId}) async {
    final picked = await guardMedia(
      pickTextFile,
      message: 'This lyrics file could not be read',
    );
    return picked.fold(Left.new, (file) async {
      if (file == null) return const Right(false);
      if (!file.endsWithAny(const ['.lrc', '.txt'])) {
        return const Left(MediaFailure('Choose an LRC lyrics file'));
      }
      return guardMedia(() async {
        await _source.save(songId, file.text);
        return true;
      }, message: 'This lyrics file could not be kept');
    });
  }

  @override
  ResultFuture<Option<String>> getFolder() => guardMedia(
    () async => Option.fromNullable(await _source.folderName()),
    message: _folderMessage,
  );

  @override
  ResultFuture<bool> pickFolder() => guardMedia(
    () async => await _source.pickFolder() != null,
    message: _folderMessage,
  );

  static const _folderMessage = 'This folder could not be used';
}
