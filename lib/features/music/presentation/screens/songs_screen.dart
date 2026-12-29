import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/media_access/domain/entities/library_access.dart';
import '../../../../core/media_access/presentation/widgets/media_async_view.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/media_sort.dart';
import '../../../../core/widgets/choice_menu.dart';
import '../../../../core/widgets/media_list_scaffold.dart';
import '../../../../core/widgets/media_search_field.dart';
import '../../../../core/widgets/message_card.dart';
import '../notifiers/song_list_notifier.dart';
import '../notifiers/songs_notifier.dart';
import '../widgets/mini_player.dart';
import '../widgets/play_from_list.dart';
import '../widgets/song_tile.dart';

class SongsScreen extends ConsumerWidget {
  const SongsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The rows themselves are watched lower down, by _SongRows.
    final showRows = ref.watch(
      shownSongsProvider.select(
        (songs) => !songs.hasError && (songs.value?.isNotEmpty ?? false),
      ),
    );
    final list = ref.read(songListProvider.notifier);
    return MediaListScaffold(
      title: 'Songs',
      bottom: const MiniPlayer(),
      search: MediaSearchField(hint: 'Search songs', onChanged: list.search),
      options: const [_SortMenu(), _GroupMenu()],
      onScanAgain: ref.read(songsProvider.notifier).scanAgain,
      sliver: showRows
          ? const _SongRows()
          : const SliverToBoxAdapter(child: _NoRows()),
    );
  }
}

class _SortMenu extends ConsumerWidget {
  const _SortMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ChoiceMenu(
    name: 'Sort by',
    selected: ref.watch(songListProvider.select((s) => s.sort)),
    choices: MediaSort.values,
    labelOf: (sort) => sort.label,
    onSelected: ref.read(songListProvider.notifier).sortBy,
  );
}

class _GroupMenu extends ConsumerWidget {
  const _GroupMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ChoiceMenu(
    name: 'Group by',
    selected: ref.watch(songListProvider.select((s) => s.group)),
    choices: SongGroup.values,
    labelOf: (group) => group.label,
    onSelected: ref.read(songListProvider.notifier).groupBy,
  );
}

class _NoRows extends ConsumerWidget {
  const _NoRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MediaAsyncView(
    value: ref.watch(shownSongsProvider),
    kind: MediaKind.audio,
    emptyMessage: 'No songs found on this phone',
    onScanAgain: ref.read(songsProvider.notifier).scanAgain,
    builder: (_) => const SizedBox.shrink(),
  );
}

class _SongRows extends ConsumerWidget {
  const _SongRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(songListRowsProvider);
    if (rows.isEmpty) {
      return const SliverToBoxAdapter(
        child: MessageCard(message: 'No songs match your search'),
      );
    }
    return SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (_, index) => switch (rows[index]) {
        SongGroupRow(:final title, :final count) => _GroupTitle(
          title: title,
          count: count,
        ),
        SongRow(:final song) => SongTile(
          key: ValueKey(song.id),
          song: song,
          onTap: () => playFromList(context, ref, [
            for (final row in rows)
              if (row is SongRow) row.song,
          ], song),
        ),
      },
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.xl,
          bottom: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(formatCount(count, 'song', 'songs'), style: text.bodyMedium),
          ],
        ),
      ),
    );
  }
}
