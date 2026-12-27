import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/video_local_data_source.dart';
import '../data/repositories/video_repository_impl.dart';
import '../domain/repositories/video_repository.dart';
import '../domain/usecases/get_video_thumbnail.dart';
import '../domain/usecases/get_videos.dart';

final videoRepositoryProvider = Provider<VideoRepository>(
  (ref) => VideoRepositoryImpl(VideoLocalDataSource()),
);

final getVideosProvider = Provider(
  (ref) => GetVideos(ref.watch(videoRepositoryProvider)),
);

final getVideoThumbnailProvider = Provider(
  (ref) => GetVideoThumbnail(ref.watch(videoRepositoryProvider)),
);
