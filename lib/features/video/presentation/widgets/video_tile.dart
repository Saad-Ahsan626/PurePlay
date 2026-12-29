import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/media_thumbnail.dart';
import '../../../../core/widgets/media_tile.dart';
import '../../domain/entities/video.dart';
import '../../domain/usecases/get_video_thumbnail.dart';
import '../notifiers/video_thumbnail_provider.dart';
import '../screens/video_player_screen.dart';
import '../video_extras.dart';
import 'watched_bar.dart';

class VideoTile extends ConsumerWidget {
  const VideoTile({super.key, required this.video});

  final Video video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MediaTile(
      leading: _Thumbnail(videoId: video.id),
      title: video.name,
      subtitle: '${video.folder}, ${formatSize(video.sizeBytes)}',
      // Android doesn't know the length of some formats, such as AVI.
      duration: video.duration == Duration.zero
          ? ''
          : formatDuration(video.duration),
      onTap: () => VideoPlayerScreen.open(context, video),
      action: ref.watch(videoMenuProvider)?.call(video),
    );
  }
}

class _Thumbnail extends ConsumerWidget {
  const _Thumbnail({required this.videoId});

  static const _pixels = 320;

  final int videoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = GetVideoThumbnailParams(videoId: videoId, size: _pixels);
    final bytes = ref.watch(
      videoThumbnailProvider(
        params,
      ).select((image) => image.value?.toNullable()),
    );
    return Stack(
      children: [
        MediaThumbnail(
          bytes: bytes,
          width: 88,
          height: 52,
          icon: Icons.videocam_outlined,
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: WatchedBar(videoId: videoId),
        ),
      ],
    );
  }
}
