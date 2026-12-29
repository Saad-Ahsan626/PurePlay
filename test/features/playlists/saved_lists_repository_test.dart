import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/features/playlists/data/repositories/saved_lists_repository_impl.dart';
import 'package:pureplay/features/playlists/domain/entities/favourite_kind.dart';
import 'package:pureplay/features/playlists/domain/entities/playlist.dart';
import 'package:pureplay/features/playlists/domain/entities/saved_item.dart';
import 'package:pureplay/features/playlists/domain/entities/song_plays.dart';

void main() {
  late Directory folder;
  late SavedListsRepositoryImpl lists;
  const song = SavedItem(id: 1, name: 'دل دل پاکستان', size: 61000);

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('pureplay_test');
    lists = SavedListsRepositoryImpl(() async => folder);
  });
  tearDown(() => folder.delete(recursive: true));

  test('starts empty', () async {
    expect((await lists.getPlaylists()).toNullable(), isEmpty);
    expect((await lists.getSongPlays()).toNullable(), isEmpty);
    for (final kind in FavouriteKind.values) {
      expect((await lists.getFavourites(kind)).toNullable(), isEmpty);
    }
  });

  test('everything comes back after a restart', () async {
    final when = DateTime(2026, 12, 29, 8);
    await lists.saveFavourites(FavouriteKind.songs, [song]);
    await lists.savePlaylists(const [
      Playlist(id: 3, name: 'Road trip', songs: [song]),
    ]);
    await lists.saveSongPlays([
      SongPlays(song: song, count: 4, lastPlayed: when),
    ]);

    final next = SavedListsRepositoryImpl(() async => folder);
    expect((await next.getFavourites(FavouriteKind.songs)).toNullable(), [
      song,
    ]);
    expect(
      (await next.getFavourites(FavouriteKind.videos)).toNullable(),
      isEmpty,
    );
    final playlist = (await next.getPlaylists()).toNullable()!.single;
    expect((playlist.id, playlist.name), (3, 'Road trip'));
    expect(playlist.songs, [song]);
    final plays = (await next.getSongPlays()).toNullable()!.single;
    expect((plays.song, plays.count, plays.lastPlayed), (song, 4, when));
  });

  test('the last of two quick saves wins', () async {
    lists.saveFavourites(FavouriteKind.songs, [song]).ignore();
    await lists.saveFavourites(FavouriteKind.songs, []);
    expect(
      (await lists.getFavourites(FavouriteKind.songs)).toNullable(),
      isEmpty,
    );
  });

  test('damaged files and a missing folder are storage failures', () async {
    await File('${folder.path}/playlists.json').writeAsString('[{"id":');
    await File('${folder.path}/song_plays.json').writeAsString('[{"id":1}]');
    for (final result in [
      await lists.getPlaylists(),
      await lists.getSongPlays(),
      await SavedListsRepositoryImpl(
        () async => Directory('${folder.path}/none'),
      ).savePlaylists(const []),
    ]) {
      expect(result.getLeft().toNullable(), isA<StorageFailure>());
    }
  });
}
