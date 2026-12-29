import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/messages/message_notifier.dart';
import '../../features/music/domain/entities/song.dart';
import '../../features/music/presentation/notifiers/player_notifier.dart';
import '../../features/music/presentation/song_extras.dart';
import '../../features/playlists/domain/entities/favourite_kind.dart';
import '../../features/playlists/domain/entities/saved_item.dart';
import '../../features/playlists/presentation/notifiers/favourites_notifier.dart';
import '../../features/playlists/presentation/notifiers/playlists_notifier.dart';
import '../../features/playlists/presentation/widgets/add_to_playlist.dart';
import '../../features/playlists/presentation/widgets/favourite_button.dart';
import '../../features/video/domain/entities/video.dart';
import '../../features/video/presentation/notifiers/videos_notifier.dart';
import '../../features/video/presentation/screens/video_player_screen.dart';
import '../../features/video/presentation/video_extras.dart';
import 'saved_media.dart';

/// Gives the music and video screens their favourite and playlist buttons.
final List<Override> mediaExtras = [
  songMenuProvider.overrideWithValue((song) => SongMenu(song: song)),
  songButtonsProvider.overrideWithValue((song) => _SongButtons(song: song)),
  videoMenuProvider.overrideWithValue(
    (video) => _FavouriteMenu(
      kind: FavouriteKind.videos,
      item: video.saved,
      song: video.asSong,
    ),
  ),
  videoButtonsProvider.overrideWithValue(
    (video) => FavouriteButton(kind: FavouriteKind.videos, item: video.saved),
  ),
];

class SongMenu extends ConsumerWidget {
  const SongMenu({super.key, required this.song, this.playlistId});

  final Song song;

  /// The playlist this row is in, if any.
  final int? playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = playlistId;
    return _FavouriteMenu(
      kind: FavouriteKind.songs,
      item: song.saved,
      song: song,
      others: {
        'Add to playlist': () => addToPlaylist(context, ref, song.saved),
        if (id != null)
          'Remove from playlist': () =>
              ref.read(playlistsProvider.notifier).removeSongs(id, {song.id}),
      },
    );
  }
}

class _FavouriteMenu extends ConsumerWidget {
  const _FavouriteMenu({
    required this.kind,
    required this.item,
    required this.song,
    this.others = const {},
  });

  final FavouriteKind kind;
  final SavedItem item;

  /// What goes in the queue.
  final Song song;
  final Map<String, VoidCallback> others;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavourite = ref.watch(
      favouriteIdsProvider(kind).select((ids) => ids.contains(item.id)),
    );
    final player = ref.read(playerProvider.notifier);
    final choices = {
      'Play next': () => player.addToQueue(song, next: true),
      'Add to queue': () => player.addToQueue(song, next: false),
      isFavourite ? 'Remove from favourites' : 'Add to favourites': () =>
          ref.read(favouritesProvider(kind).notifier).toggle(item),
      ...others,
    };
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Options for ${item.name}',
      onSelected: (run) => run(),
      icon: const Icon(Icons.more_vert),
      itemBuilder: (_) => [
        for (final MapEntry(key: label, value: run) in choices.entries)
          PopupMenuItem(value: run, child: Text(label)),
      ],
    );
  }
}

class _SongButtons extends ConsumerWidget {
  const _SongButtons({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (song.isVideo)
        IconButton(
          tooltip: 'Watch this video',
          onPressed: () => _watch(context, ref),
          icon: const Icon(Icons.ondemand_video),
        )
      else
        IconButton(
          tooltip: 'Add to playlist',
          onPressed: () => addToPlaylist(context, ref, song.saved),
          icon: const Icon(Icons.playlist_add),
        ),
      if (!song.isVideo)
        FavouriteButton(kind: FavouriteKind.songs, item: song.saved)
      else if (ref.watch(videosProvider.select(_find)) case final video?)
        FavouriteButton(kind: FavouriteKind.videos, item: video.saved),
    ],
  );

  /// The video whose sound this is.
  Video? _find(AsyncValue<List<Video>> videos) =>
      videos.value?.where((video) => video.id == song.id).firstOrNull;

  /// Goes on from where the sound is now.
  void _watch(BuildContext context, WidgetRef ref) {
    final video = _find(ref.read(videosProvider));
    if (video == null) {
      ref
          .read(messageProvider.notifier)
          .show("This video can't be found on this phone");
      return;
    }
    VideoPlayerScreen.open(
      context,
      video,
      from: ref.read(playbackPositionProvider).value?.position,
    );
  }
}
