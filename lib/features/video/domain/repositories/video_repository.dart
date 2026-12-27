import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';
import '../entities/video.dart';

abstract interface class VideoRepository {
  /// Newest first.
  ResultFuture<List<Video>> getVideos();

  /// `None` when no frame can be read.
  ResultFuture<Option<Uint8List>> getThumbnail({
    required int videoId,
    required int size,
  });
}
