import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/messages/message_notifier.dart';
import '../../../../core/utils/typedefs.dart';
import '../../di/playlists_providers.dart';
import '../../domain/entities/playlist.dart';
import '../../domain/entities/saved_item.dart';
import '../../domain/usecases/save_playlists.dart';
import 'saved_list_notifier.dart';

final playlistsProvider =
    AsyncNotifierProvider<PlaylistsNotifier, List<Playlist>>(
      PlaylistsNotifier.new,
    );

class PlaylistsNotifier extends SavedListNotifier<Playlist> {
  @override
  ResultFuture<List<Playlist>> read() => ref.watch(getPlaylistsProvider).call();

  @override
  ResultFuture<Unit> save(List<Playlist> list) => ref
      .read(savePlaylistsProvider)
      .call(SavePlaylistsParams(playlists: list));

  bool isNameTaken(String name) =>
      state.value?.any(
        (playlist) => playlist.name.toLowerCase() == name.toLowerCase(),
      ) ??
      false;

  /// The new playlist comes last. [first] is its first song, if any.
  Future<void> create(String name, {SavedItem? first}) async {
    final isSaved = await change((now) {
      final lastId = now.fold(0, (id, playlist) => max(id, playlist.id));
      return [
        ...now,
        Playlist(id: lastId + 1, name: name, songs: [?first]),
      ];
    });
    if (isSaved && first != null) _say('Added to $name');
  }

  Future<void> rename(int playlistId, String name) =>
      _edit(playlistId, (playlist) => playlist.copyWith(name: name));

  Future<void> delete(int playlistId) => change(
    (now) => [
      for (final playlist in now)
        if (playlist.id != playlistId) playlist,
    ],
  );

  /// Moves a playlist to [to], counted after it was taken out.
  Future<void> move(int from, int to) => change((now) {
    final next = [...now];
    final moved = next.removeAt(from);
    return next..insert(to, moved);
  });

  Future<void> add(Playlist playlist, SavedItem song) async {
    if (playlist.contains(song.id)) return _say('Already in ${playlist.name}');
    final isSaved = await _edit(playlist.id, (now) => _with(now, song));
    if (isSaved) _say('Added to ${playlist.name}');
  }

  /// Adds the song, or takes it out when it is already there.
  Future<void> toggle(int playlistId, SavedItem song) => _edit(
    playlistId,
    (now) =>
        now.contains(song.id) ? _without(now, {song.id}) : _with(now, song),
  );

  Future<void> removeSongs(int playlistId, Set<int> songIds) =>
      _edit(playlistId, (now) => _without(now, songIds));

  Future<void> reorder(int playlistId, List<int> songIds) =>
      _edit(playlistId, (now) => now.inOrder(songIds));

  Future<void> relink(SavedItemFinder finder) => change((now) {
    var changed = false;
    final next = [
      for (final playlist in now)
        () {
          final songs = finder.relink(
            playlist.songs,
            itemOf: (song) => song,
            moveTo: (_, song) => song,
          );
          if (identical(songs, playlist.songs)) return playlist;
          changed = true;
          return playlist.copyWith(songs: songs);
        }(),
    ];
    return changed ? next : now;
  });

  Playlist _with(Playlist playlist, SavedItem song) =>
      playlist.contains(song.id)
      ? playlist
      : playlist.copyWith(songs: [...playlist.songs, song]);

  Playlist _without(Playlist playlist, Set<int> songIds) => playlist.copyWith(
    songs: [
      for (final song in playlist.songs)
        if (!songIds.contains(song.id)) song,
    ],
  );

  Future<bool> _edit(int id, Playlist Function(Playlist) edit) => change(
    (now) => [
      for (final playlist in now) playlist.id == id ? edit(playlist) : playlist,
    ],
  );

  void _say(String text) => ref.read(messageProvider.notifier).show(text);
}
