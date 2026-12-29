import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/media_sort.dart';
import '../../domain/entities/song.dart';
import 'songs_notifier.dart';

enum SongGroup {
  none('None'),
  album('Album'),
  artist('Artist'),
  folder('Folder');

  const SongGroup(this.label);

  final String label;
}

class SongListState {
  const SongListState({
    this.query = '',
    this.sort = MediaSort.newest,
    this.group = SongGroup.none,
  });

  final String query;
  final MediaSort sort;
  final SongGroup group;

  SongListState copyWith({String? query, MediaSort? sort, SongGroup? group}) =>
      SongListState(
        query: query ?? this.query,
        sort: sort ?? this.sort,
        group: group ?? this.group,
      );
}

final songListProvider =
    NotifierProvider.autoDispose<SongListNotifier, SongListState>(
      SongListNotifier.new,
    );

class SongListNotifier extends Notifier<SongListState> {
  @override
  SongListState build() => const SongListState();

  void search(String query) => state = state.copyWith(query: query);

  void sortBy(MediaSort sort) => state = state.copyWith(sort: sort);

  void groupBy(SongGroup group) => state = state.copyWith(group: group);
}

/// A row in the full list: a group title or a song.
sealed class SongListRow {
  const SongListRow();
}

class SongGroupRow extends SongListRow {
  const SongGroupRow(this.title, this.count);

  final String title;
  final int count;
}

class SongRow extends SongListRow {
  const SongRow(this.song);

  final Song song;
}

final songListRowsProvider = Provider.autoDispose<List<SongListRow>>((ref) {
  final songs = ref.watch(shownSongsProvider).value ?? const <Song>[];
  final options = ref.watch(songListProvider);
  final found = searchAndSort(
    songs,
    query: options.query,
    sort: options.sort,
    name: (song) => song.title,
    searchText: (song) =>
        '${song.title} ${song.artist.toNullable() ?? ''} '
        '${song.album.toNullable() ?? ''}',
    addedAt: (song) => song.addedAt,
    duration: (song) => song.duration,
  );

  String groupOf(Song song) => switch (options.group) {
    SongGroup.none => '',
    SongGroup.album => song.album.match(() => 'Unknown album', (name) => name),
    SongGroup.artist => song.artist.match(
      () => 'Unknown artist',
      (name) => name,
    ),
    SongGroup.folder => song.folder,
  };

  if (options.group == SongGroup.none) {
    return [for (final song in found) SongRow(song)];
  }
  final groups = <String, List<Song>>{};
  for (final song in found) {
    groups.putIfAbsent(groupOf(song), () => []).add(song);
  }
  final titles = groups.keys.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return [
    for (final title in titles) ...[
      SongGroupRow(title, groups[title]!.length),
      for (final song in groups[title]!) SongRow(song),
    ],
  ];
});
