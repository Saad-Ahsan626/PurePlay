import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/music_repository.dart';
import '../datasources/music_local_data_source.dart';

class MusicRepositoryImpl implements MusicRepository {
  const MusicRepositoryImpl(this._source);

  final MusicLocalDataSource _source;

  @override
  ResultFuture<List<Song>> getSongs() => guardMedia(() async {
    final models = await _source.getSongs();
    return [for (final model in models) model.toEntity()];
  }, message: 'Songs could not be read');

  @override
  ResultFuture<Option<Uint8List>> getArtwork({
    required int songId,
    required int albumId,
    required int size,
    required bool isVideo,
  }) => guardMedia(
    () async => Option.fromNullable(
      await (isVideo
          ? _source.getVideoFrame(songId, size)
          : _source.getArtwork(songId, albumId, size)),
    ),
    message: 'Artwork could not be read',
  );
}
