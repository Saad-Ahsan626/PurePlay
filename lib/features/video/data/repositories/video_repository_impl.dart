import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/video.dart';
import '../../domain/repositories/video_repository.dart';
import '../datasources/video_local_data_source.dart';

class VideoRepositoryImpl implements VideoRepository {
  const VideoRepositoryImpl(this._source);

  final VideoLocalDataSource _source;

  @override
  ResultFuture<List<Video>> getVideos() => guardMedia(() async {
    final models = await _source.getVideos();
    return [for (final model in models) model.toEntity()];
  }, message: 'Videos could not be read');

  @override
  ResultFuture<Option<Uint8List>> getThumbnail({
    required int videoId,
    required int size,
  }) => guardMedia(
    () async => Option.fromNullable(await _source.getThumbnail(videoId, size)),
    message: 'Thumbnail could not be read',
  );
}
