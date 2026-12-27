import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/video_repository.dart';

class GetVideoThumbnail
    extends UseCaseWithParams<Option<Uint8List>, GetVideoThumbnailParams> {
  const GetVideoThumbnail(this._repository);

  final VideoRepository _repository;

  @override
  ResultFuture<Option<Uint8List>> call(GetVideoThumbnailParams params) =>
      _repository.getThumbnail(videoId: params.videoId, size: params.size);
}

class GetVideoThumbnailParams {
  const GetVideoThumbnailParams({required this.videoId, required this.size});

  final int videoId;
  final int size;

  @override
  bool operator ==(Object other) =>
      other is GetVideoThumbnailParams &&
      other.videoId == videoId &&
      other.size == size;

  @override
  int get hashCode => Object.hash(videoId, size);
}
