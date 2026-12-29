import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/media_access/domain/entities/library_access.dart';
import '../../../../core/media_access/presentation/widgets/media_async_view.dart';
import '../../../../core/utils/media_sort.dart';
import '../../../../core/widgets/choice_menu.dart';
import '../../../../core/widgets/media_list_scaffold.dart';
import '../../../../core/widgets/media_search_field.dart';
import '../../../../core/widgets/message_card.dart';
import '../notifiers/video_list_notifier.dart';
import '../notifiers/videos_notifier.dart';
import '../widgets/video_tile.dart';

class VideosScreen extends ConsumerWidget {
  const VideosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The rows themselves are watched lower down, by _VideoRows.
    final showRows = ref.watch(
      shownVideosProvider.select(
        (videos) => !videos.hasError && (videos.value?.isNotEmpty ?? false),
      ),
    );
    final list = ref.read(videoListProvider.notifier);
    return MediaListScaffold(
      title: 'Videos',
      search: MediaSearchField(hint: 'Search videos', onChanged: list.search),
      options: const [_SortMenu()],
      onScanAgain: ref.read(videosProvider.notifier).scanAgain,
      sliver: showRows
          ? const _VideoRows()
          : const SliverToBoxAdapter(child: _NoRows()),
    );
  }
}

class _SortMenu extends ConsumerWidget {
  const _SortMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ChoiceMenu(
    name: 'Sort by',
    selected: ref.watch(videoListProvider.select((s) => s.sort)),
    choices: MediaSort.values,
    labelOf: (sort) => sort.label,
    onSelected: ref.read(videoListProvider.notifier).sortBy,
  );
}

class _NoRows extends ConsumerWidget {
  const _NoRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MediaAsyncView(
    value: ref.watch(shownVideosProvider),
    kind: MediaKind.video,
    emptyMessage: 'No videos found on this phone',
    onScanAgain: ref.read(videosProvider.notifier).scanAgain,
    builder: (_) => const SizedBox.shrink(),
  );
}

class _VideoRows extends ConsumerWidget {
  const _VideoRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videos = ref.watch(videoListRowsProvider);
    if (videos.isEmpty) {
      return const SliverToBoxAdapter(
        child: MessageCard(message: 'No videos match your search'),
      );
    }
    return SliverList.builder(
      itemCount: videos.length,
      itemBuilder: (_, index) =>
          VideoTile(key: ValueKey(videos[index].id), video: videos[index]),
    );
  }
}
