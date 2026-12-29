import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/media_access/domain/entities/library_access.dart';
import '../../core/widgets/message_card.dart';
import '../../features/playlists/domain/entities/favourite_kind.dart';
import '../../features/playlists/presentation/notifiers/favourites_notifier.dart';
import '../../features/video/presentation/notifiers/videos_notifier.dart';
import '../../features/video/presentation/widgets/video_tile.dart';
import 'saved_list_scaffold.dart';
import 'saved_media.dart';

class FavouriteVideosScreen extends ConsumerWidget {
  const FavouriteVideosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SavedListScaffold(
    title: 'Favourite videos',
    kind: MediaKind.video,
    found: ref.watch(favouriteVideosProvider),
    empty: const MessageCard(
      message: 'Tap the heart while a video plays to keep it here',
    ),
    onScanAgain: ref.read(videosProvider.notifier).scanAgain,
    onRemoveMissing: ref
        .read(favouritesProvider(FavouriteKind.videos).notifier)
        .removeAll,
    sliver: (videos) => SliverList.builder(
      itemCount: videos.length,
      itemBuilder: (_, index) =>
          VideoTile(key: ValueKey(videos[index].id), video: videos[index]),
    ),
  );
}
