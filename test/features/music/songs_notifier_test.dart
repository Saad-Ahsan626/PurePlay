import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/core/media_access/domain/entities/library_access.dart';
import 'package:pureplay/core/media_access/presentation/notifiers/media_access_notifier.dart';
import 'package:pureplay/core/settings/presentation/notifiers/settings_notifier.dart';
import 'package:pureplay/core/utils/media_sort.dart';
import 'package:pureplay/features/music/presentation/notifiers/song_list_notifier.dart';
import 'package:pureplay/features/music/presentation/notifiers/songs_notifier.dart';

import '../../helpers/fakes.dart';

void main() {
  ProviderContainer containerWith(FakeAccess access, FakeMusic music) {
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: overrides(access: access, music: music),
    );
    container.listen(songsProvider, (_, _) {});
    return container;
  }

  test('does not read files without access, and reads after a yes', () async {
    final music = FakeMusic([song(1, 'A')]);
    final container = containerWith(FakeAccess(noAccess), music);

    await expectLater(
      container.read(songsProvider.future),
      throwsA(isA<PermissionFailure>()),
    );
    expect(music.reads, 0);

    await container.read(mediaAccessProvider.notifier).request({
      MediaKind.audio,
    });
    // The new access reaches the songs a moment later.
    await pumpEventQueue();
    expect(container.read(songsProvider).value, hasLength(1));
  });

  test('scan again shows a failure, then recovers', () async {
    final music = FakeMusic([song(1, 'A')]);
    final container = containerWith(FakeAccess(allAccess), music);
    await container.read(songsProvider.future);

    music.result = const Left(MediaFailure('Songs could not be read'));
    await container.read(songsProvider.notifier).scanAgain();
    expect(container.read(songsProvider).error, isA<MediaFailure>());

    music.result = Right([song(1, 'A'), song(2, 'B')]);
    await container.read(songsProvider.notifier).scanAgain();
    expect(container.read(songsProvider).value, hasLength(2));
  });

  test('blocked access is remembered after coming back', () async {
    const blocked = LibraryAccess(
      audio: MediaAccess.blocked,
      video: MediaAccess.granted,
    );
    final access = FakeAccess(noAccess, afterRequest: blocked);
    final container = containerWith(access, FakeMusic());
    await container.read(mediaAccessProvider.future);
    await container.read(mediaAccessProvider.notifier).request({
      MediaKind.audio,
    });

    access.now = const LibraryAccess(
      audio: MediaAccess.denied,
      video: MediaAccess.granted,
    );
    await container.read(mediaAccessProvider.notifier).refresh();
    expect(container.read(mediaAccessProvider).value, blocked);

    access.now = allAccess;
    await container.read(mediaAccessProvider.notifier).refresh();
    expect(container.read(mediaAccessProvider).value, allAccess);
  });

  group('full list', () {
    late ProviderContainer container;
    late SongListNotifier list;

    setUp(() async {
      container = containerWith(
        FakeAccess(allAccess),
        FakeMusic([
          song(1, 'banana', artist: 'Zed', album: 'Fruit', seconds: 30),
          song(2, 'Apple', artist: 'amy', album: 'Fruit', seconds: 90),
          song(3, 'Cherry', seconds: 60),
        ]),
      );
      await container.read(songsProvider.future);
      await container.read(settingsProvider.future);
      container.listen(songListRowsProvider, (_, _) {});
      list = container.read(songListProvider.notifier);
    });

    List<String> rows() => [
      for (final row in container.read(songListRowsProvider))
        switch (row) {
          SongGroupRow(:final title, :final count) => '# $title $count',
          SongRow(:final song) => song.title,
        },
    ];

    test('sorts', () {
      expect(rows(), ['Cherry', 'Apple', 'banana']);
      list.sortBy(MediaSort.name);
      expect(rows(), ['Apple', 'banana', 'Cherry']);
      list.sortBy(MediaSort.longest);
      expect(rows(), ['Apple', 'Cherry', 'banana']);
    });

    test('searches title, artist and album, in any order', () {
      list.search('FRUIT zed');
      expect(rows(), ['banana']);
      list.search('nothing');
      expect(rows(), isEmpty);
    });

    test('groups', () {
      list
        ..sortBy(MediaSort.name)
        ..groupBy(SongGroup.artist);
      expect(rows(), [
        '# amy 1',
        'Apple',
        '# Unknown artist 1',
        'Cherry',
        '# Zed 1',
        'banana',
      ]);
    });
  });
}
