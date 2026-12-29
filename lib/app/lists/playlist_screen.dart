import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/media_access/domain/entities/library_access.dart';
import '../../core/widgets/message_card.dart';
import '../../features/music/domain/entities/song.dart';
import '../../features/music/presentation/notifiers/songs_notifier.dart';
import '../../features/music/presentation/widgets/play_from_list.dart';
import '../../features/music/presentation/widgets/song_tile.dart';
import '../../features/playlists/domain/entities/playlist.dart';
import '../../features/playlists/presentation/notifiers/playlists_notifier.dart';
import '../../features/playlists/presentation/widgets/playlist_dialogs.dart';
import 'add_songs_screen.dart';
import 'drag_handle.dart';
import 'media_extras.dart';
import 'saved_list_scaffold.dart';
import 'saved_media.dart';

class PlaylistScreen extends ConsumerStatefulWidget {
  const PlaylistScreen({super.key, required this.playlistId});

  final int playlistId;

  @override
  ConsumerState<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends ConsumerState<PlaylistScreen> {
  /// While moving songs, each row has a handle in place of its menu.
  bool _isMoving = false;

  int get _id => widget.playlistId;

  PlaylistsNotifier get _playlists => ref.read(playlistsProvider.notifier);

  void _addSongs() => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => AddSongsScreen(playlistId: _id)),
  );

  Future<void> _rename(String current) async {
    final playlists = _playlists;
    final name = await askPlaylistName(
      context,
      isTaken: playlists.isNameTaken,
      current: current,
    );
    if (name != null) await playlists.rename(_id, name);
  }

  Future<void> _delete(String name) async {
    if (!await confirmDelete(context, name) || !mounted) return;
    final playlists = _playlists;
    Navigator.of(context).pop();
    await playlists.delete(_id);
  }

  void _move(List<Song> songs, int from, int to) {
    final ids = [for (final song in songs) song.id];
    final moved = ids.removeAt(from);
    _playlists.reorder(_id, ids..insert(placeAfterRemoval(from, to), moved));
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(
      playlistsProvider.select(
        (state) => state.value
            ?.cast<Playlist?>()
            .firstWhere((playlist) => playlist?.id == _id, orElse: () => null)
            ?.name,
      ),
    );
    // Only while the screen closes after "Delete".
    if (name == null) return const Scaffold();
    return SavedListScaffold(
      title: name,
      kind: MediaKind.audio,
      found: ref.watch(playlistSongsProvider(_id)),
      empty: MessageCard(
        message: 'This playlist is empty',
        actionLabel: 'Add songs',
        onAction: _addSongs,
      ),
      onScanAgain: ref.read(songsProvider.notifier).scanAgain,
      onRemoveMissing: (ids) => _playlists.removeSongs(_id, ids),
      actions: _isMoving
          ? [
              TextButton(
                onPressed: () => setState(() => _isMoving = false),
                child: const Text('Done'),
              ),
            ]
          : [
              IconButton(
                tooltip: 'Add songs',
                onPressed: _addSongs,
                icon: const Icon(Icons.add),
              ),
              PopupMenuButton<VoidCallback>(
                tooltip: 'Playlist options',
                onSelected: (run) => run(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: () => setState(() => _isMoving = true),
                    child: const Text('Change order'),
                  ),
                  PopupMenuItem(
                    value: () => _rename(name),
                    child: const Text('Rename'),
                  ),
                  PopupMenuItem(
                    value: () => _delete(name),
                    child: const Text('Delete playlist'),
                  ),
                ],
              ),
            ],
      sliver: (songs) => SliverReorderableList(
        itemCount: songs.length,
        proxyDecorator: DragHandle.lift,
        onReorder: (from, to) => _move(songs, from, to),
        itemBuilder: (_, index) {
          final song = songs[index];
          return SongTile(
            key: ValueKey(song.id),
            song: song,
            onTap: () => playFromList(context, ref, songs, song),
            action: _isMoving
                ? DragHandle(index: index)
                : SongMenu(song: song, playlistId: _id),
          );
        },
      ),
    );
  }
}
