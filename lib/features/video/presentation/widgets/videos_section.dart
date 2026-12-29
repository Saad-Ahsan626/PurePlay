import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/media_access/domain/entities/library_access.dart';
import '../../../../core/media_access/presentation/widgets/media_async_view.dart';
import '../../../../core/widgets/media_section.dart';
import '../notifiers/videos_notifier.dart';
import '../screens/videos_screen.dart';
import 'limited_access_note.dart';
import 'video_tile.dart';

/// The newest videos, with a way to the full list.
class VideosSection extends ConsumerWidget {
  const VideosSection({super.key});

  static const _shown = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videos = ref.watch(shownVideosProvider);
    final hasVideos = !videos.hasError && (videos.value?.isNotEmpty ?? false);
    return MediaSection(
      title: 'Videos',
      onSeeAll: hasVideos
          ? () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const VideosScreen()),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LimitedAccessNote(),
          MediaAsyncView(
            value: videos,
            kind: MediaKind.video,
            emptyMessage: 'No videos found on this phone',
            onScanAgain: ref.read(videosProvider.notifier).scanAgain,
            builder: (items) => Column(
              children: [
                for (final video in items.take(_shown))
                  VideoTile(key: ValueKey(video.id), video: video),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
