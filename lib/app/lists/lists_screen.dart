import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/failures.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/media_thumbnail.dart';
import '../../core/widgets/media_tile.dart';
import '../../core/widgets/message_card.dart';
import '../../features/music/presentation/widgets/mini_player.dart';
import '../../features/playlists/domain/entities/playlist.dart';
import '../../features/playlists/presentation/notifiers/playlists_notifier.dart';
import '../../features/playlists/presentation/widgets/playlist_dialogs.dart';
import 'drag_handle.dart';
import 'favourite_videos_screen.dart';
import 'playlist_screen.dart';
import 'saved_media.dart';
import 'saved_songs_screen.dart';

/// Favourites, play history and playlists.
class ListsScreen extends ConsumerWidget {
  const ListsScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const ListsScreen()));

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final playlists = ref.read(playlistsProvider.notifier);
    final name = await askPlaylistName(context, isTaken: playlists.isNameTaken);
    if (name != null) await playlists.create(name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUnreadable = ref.watch(playlistsProvider.select((s) => s.hasError));
    return Scaffold(
      bottomNavigationBar: const MiniPlayer(),
      appBar: AppBar(title: const Text('Your lists')),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            sliver: SliverList.list(
              children: [
                const _SongsRow(
                  list: SongList.favourites,
                  icon: Icons.favorite_border,
                ),
                const _VideosRow(),
                const _SongsRow(list: SongList.recent, icon: Icons.history),
                const _SongsRow(list: SongList.most, icon: Icons.trending_up),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Playlists',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (!isUnreadable)
                      TextButton.icon(
                        onPressed: () => _create(context, ref),
                        icon: const Icon(Icons.add),
                        label: const Text('New playlist'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            sliver: _Playlists(),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
    );
  }
}

class _Playlists extends ConsumerWidget {
  const _Playlists();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playlistsProvider);
    if (state.error case final error?) {
      return SliverToBoxAdapter(
        child: MessageCard(
          message: error is Failure ? error.message : 'Something went wrong',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(playlistsProvider),
        ),
      );
    }
    final playlists = state.value;
    if (playlists == null) return const SliverToBoxAdapter();
    if (playlists.isEmpty) {
      return const SliverToBoxAdapter(
        child: MessageCard(message: 'No playlists yet'),
      );
    }
    return SliverReorderableList(
      itemCount: playlists.length,
      proxyDecorator: DragHandle.lift,
      onReorder: (from, to) => ref
          .read(playlistsProvider.notifier)
          .move(from, placeAfterRemoval(from, to)),
      itemBuilder: (_, index) => _PlaylistRow(
        key: ValueKey(playlists[index].id),
        playlist: playlists[index],
        handle: playlists.length > 1 ? DragHandle(index: index) : null,
      ),
    );
  }
}

class _PlaylistRow extends ConsumerWidget {
  const _PlaylistRow({super.key, required this.playlist, this.handle});

  final Playlist playlist;
  final Widget? handle;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Row(
    icon: Icons.queue_music,
    title: playlist.name,
    count: ref.watch(
      playlistSongsProvider(playlist.id).select((s) => s.value?.items.length),
    ),
    action: handle,
    screen: (_) => PlaylistScreen(playlistId: playlist.id),
  );
}

class _SongsRow extends ConsumerWidget {
  const _SongsRow({required this.list, required this.icon});

  final SongList list;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Row(
    icon: icon,
    title: list.title,
    count: ref.watch(
      savedSongsProvider(list).select((s) => s.value?.items.length),
    ),
    screen: (_) => SavedSongsScreen(list: list),
  );
}

class _VideosRow extends ConsumerWidget {
  const _VideosRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Row(
    icon: Icons.videocam_outlined,
    title: 'Favourite videos',
    count: ref.watch(
      favouriteVideosProvider.select((s) => s.value?.items.length),
    ),
    isVideo: true,
    screen: (_) => const FavouriteVideosScreen(),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.count,
    required this.screen,
    this.isVideo = false,
    this.action,
  });

  final IconData icon;
  final String title;

  /// Null until the files are read.
  final int? count;
  final WidgetBuilder screen;
  final bool isVideo;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final files = count;
    return MediaTile(
      leading: MediaThumbnail(bytes: null, width: 48, height: 48, icon: icon),
      title: title,
      subtitle: files == null
          ? ''
          : isVideo
          ? formatCount(files, 'video', 'videos')
          : formatCount(files, 'song', 'songs'),
      duration: '',
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute<void>(builder: screen)),
      action: action,
    );
  }
}
