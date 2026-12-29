import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/app/app.dart';
import 'package:pureplay/app/lists/drag_handle.dart';
import 'package:pureplay/app/lists/play_recorder.dart';
import 'package:pureplay/app/lists/saved_media.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/features/music/domain/entities/song.dart';
import 'package:pureplay/features/playlists/domain/entities/favourite_kind.dart';
import 'package:pureplay/features/playlists/domain/entities/playlist.dart';
import 'package:pureplay/features/playlists/domain/entities/saved_item.dart';

import '../helpers/fake_player.dart';
import '../helpers/fake_saved_lists.dart';
import '../helpers/fakes.dart';

Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

void main() {
  late FakePlayer player;
  late FakeSavedLists lists;
  late ProviderContainer container;
  final cedar = song(3, 'Cedar');
  final birch = song(2, 'Birch');
  final alder = song(1, 'Alder', seconds: 20);
  const gone = SavedItem(id: 99, name: 'Gone', size: 1);

  setUp(() {
    player = FakePlayer();
    lists = FakeSavedLists();
  });

  Future<void> open(WidgetTester tester, {List<Song>? songs}) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: overrides(
          access: FakeAccess(allAccess),
          music: FakeMusic(songs ?? [cedar, birch, alder]),
          video: FakeVideo([video(1, 'Hill trip.mp4')]),
          player: player,
          lists: lists,
        ),
        child: Consumer(
          builder: (_, ref, child) {
            ref.listen(playRecorderProvider, (_, _) {}); // As in main.dart.
            return child!;
          },
          child: const PurePlayApp(),
        ),
      ),
    );
    container = ProviderScope.containerOf(
      tester.element(find.byType(PurePlayApp)),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.tap(what);
    await settle(tester);
  }

  Future<void> closeMessage(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 4));

  Iterable<int> songIds() => lists.playlists.single.songs.map((s) => s.id);

  Playlist trip(List<SavedItem> songs) =>
      Playlist(id: 1, name: 'Trip', songs: songs);

  testWidgets('favourites from a row, and out again', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Options for Birch'));
    await tap(tester, find.text('Add to favourites'));
    expect(lists.favourites[FavouriteKind.songs], [birch.saved]);

    await tap(tester, find.byTooltip('Your lists'));
    expect(find.text('1 song'), findsOneWidget);
    await tap(tester, find.text('Favourite songs'));
    await tap(tester, find.text('Birch'));
    expect(player.now.queue.map((s) => s.title), ['Birch']);

    await tap(tester, find.byTooltip('Options for Birch'));
    await tap(tester, find.text('Remove from favourites'));
    expect(lists.favourites[FavouriteKind.songs], isEmpty);
    expect(find.textContaining('Tap the heart'), findsOneWidget);
  });

  testWidgets('favourites from the player, and videos apart', (tester) async {
    await open(tester);
    await tap(tester, find.text('Cedar'));
    await tap(tester, find.text('Cedar').first);
    await tap(tester, find.byTooltip('Add to favourites'));
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
    await tap(tester, find.byTooltip('Close player'));

    await tap(tester, find.byTooltip('Options for Hill trip.mp4'));
    expect(find.text('Add to playlist'), findsNothing);
    await tap(tester, find.text('Add to favourites'));
    expect(lists.favourites[FavouriteKind.songs]!.single.id, 3);
    expect(lists.favourites[FavouriteKind.videos]!.single.id, 1);
  });

  testWidgets('makes a playlist while adding a song', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Options for Cedar'));
    await tap(tester, find.text('Add to playlist'));
    await tap(tester, find.text('New playlist'));
    await tester.enterText(find.byType(TextField), '  Trip ');
    await tester.pump();
    await tap(tester, find.text('Create'));
    expect(lists.playlists.single.name, 'Trip');
    expect(songIds(), [3]);
    expect(find.text('Added to Trip'), findsOneWidget);
    await closeMessage(tester);

    await tap(tester, find.byTooltip('Options for Cedar'));
    await tap(tester, find.text('Add to playlist'));
    await tap(tester, find.text('Trip'));
    expect(songIds(), [3]);
    expect(find.text('Already in Trip'), findsOneWidget);
    await closeMessage(tester);
  });

  testWidgets('a name is needed, and only once', (tester) async {
    lists.playlists = [trip(const [])];
    await open(tester);
    await tap(tester, find.byTooltip('Your lists'));
    await tap(tester, find.text('New playlist'));
    FilledButton create() =>
        tester.widget(find.widgetWithText(FilledButton, 'Create'));
    expect(create().onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'trip');
    await tester.pump();
    expect(create().onPressed, isNull);
    expect(find.textContaining('already have a playlist'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Evening');
    await tester.pump();
    await tap(tester, find.text('Create'));
    expect(lists.playlists.map((p) => (p.id, p.name)), [
      (1, 'Trip'),
      (2, 'Evening'),
    ]);
  });

  testWidgets('fills, renames and deletes a playlist', (tester) async {
    lists.playlists = [trip(const [])];
    await open(tester);
    await tap(tester, find.byTooltip('Your lists'));
    await tap(tester, find.text('Trip'));
    await tap(tester, find.text('Add songs'));
    await tap(tester, find.text('Alder'));
    await tap(tester, find.byTooltip('Add Cedar'));
    await tap(tester, find.byTooltip('Add Birch'));
    await tap(tester, find.byTooltip('Take out Cedar'));
    expect(songIds(), [1, 2]);
    await tap(tester, find.byType(BackButton));

    await tap(tester, find.byTooltip('Options for Alder'));
    await tap(tester, find.text('Remove from playlist'));
    expect(songIds(), [2]);

    await tap(tester, find.byTooltip('Playlist options'));
    await tap(tester, find.text('Rename'));
    await tester.enterText(find.byType(TextField), 'Night');
    await tester.pump();
    await tap(tester, find.text('Save'));
    expect(lists.playlists.single.name, 'Night');

    await tap(tester, find.byTooltip('Playlist options'));
    await tap(tester, find.text('Delete playlist'));
    await tap(tester, find.text('Cancel'));
    expect(lists.playlists, hasLength(1));
    await tap(tester, find.byTooltip('Playlist options'));
    await tap(tester, find.text('Delete playlist'));
    await tap(tester, find.text('Delete'));
    expect(lists.playlists, isEmpty);
    expect(find.text('No playlists yet'), findsOneWidget);
  });

  Future<void> drag(WidgetTester tester, int index, double by) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(DragHandle).at(index)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, by / 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await settle(tester);
  }

  testWidgets('changes the order of songs and playlists', (tester) async {
    lists.playlists = [
      trip([cedar.saved, gone, birch.saved, alder.saved]),
      const Playlist(id: 2, name: 'Evening', songs: []),
    ];
    await open(tester);
    await tap(tester, find.byTooltip('Your lists'));
    await drag(tester, 1, -80);
    expect(lists.playlists.map((p) => p.name), ['Evening', 'Trip']);

    await tap(tester, find.text('Trip'));
    await tap(tester, find.byTooltip('Playlist options'));
    await tap(tester, find.text('Change order'));
    await drag(tester, 0, 150);
    // The missing song keeps its place.
    expect(lists.playlists.last.songs.map((s) => s.id), [2, 99, 1, 3]);
    await tap(tester, find.text('Done'));
    expect(find.byType(DragHandle), findsNothing);
  });

  testWidgets('says which files are gone, and removes them when asked', (
    tester,
  ) async {
    lists.playlists = [
      trip([gone, cedar.saved]),
    ];
    await open(tester);
    expect(lists.saves, 0);
    await tap(tester, find.byTooltip('Your lists'));
    await tap(tester, find.text('Trip'));
    expect(find.text("1 song can't be found on this phone"), findsOneWidget);
    await tap(tester, find.text('Remove'));
    expect(songIds(), [3]);
    expect(find.textContaining("can't be found"), findsNothing);
  });

  testWidgets('a moved file is found again after a scan', (tester) async {
    lists
      ..playlists = [
        trip([SavedItem(id: 50, name: 'Cedar', size: cedar.saved.size)]),
      ]
      ..favourites = {
        FavouriteKind.songs: [
          SavedItem(id: 50, name: 'Cedar', size: cedar.saved.size),
        ],
      };
    await open(tester);
    expect(songIds(), [3]);
    expect(lists.favourites[FavouriteKind.songs], [cedar.saved]);
  });

  testWidgets('counts a song after half a minute, or half of a short one', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Cedar'));
    await tester.pump(const Duration(seconds: 20));
    expect(lists.plays, isEmpty);
    await player.pause();
    await tester.pump(const Duration(seconds: 60));
    expect(lists.plays, isEmpty);
    await player.resume();
    await tester.pump(const Duration(seconds: 12));
    expect(lists.plays.single.song, cedar.saved);

    await player.skipTo(1); // 20 seconds long
    await tester.pump(const Duration(seconds: 12));
    await player.skipTo(3);
    await tester.pump(const Duration(seconds: 92)); // Repeats once.
    expect(lists.plays.map((p) => (p.song.name, p.count)), [
      ('Cedar', 3),
      ('Alder', 1),
    ]);
    await player.skipTo(1);
    await tester.pump(const Duration(seconds: 12));
    await player.pause();
    await settle(tester);

    List<String> titles(SongList list) => [
      for (final song
          in container.read(savedSongsProvider(list)).requireValue.items)
        song.title,
    ];
    expect(titles(SongList.recent), ['Alder', 'Cedar']);
    expect(titles(SongList.most), ['Cedar', 'Alder']);
  });

  testWidgets('a list that can not be read is never saved over', (
    tester,
  ) async {
    lists.readFailure = const StorageFailure('Your lists could not be read');
    await open(tester);
    await tap(tester, find.byTooltip('Options for Cedar'));
    await tap(tester, find.text('Add to favourites'));
    expect(find.text('Your lists could not be read'), findsOneWidget);
    expect(lists.saves, 0);
    await closeMessage(tester);

    await tap(tester, find.byTooltip('Your lists'));
    lists.readFailure = null;
    await tap(tester, find.text('Try again'));
    expect(find.text('No playlists yet'), findsOneWidget);
  });

  testWidgets('says when a change could not be saved', (tester) async {
    lists.saveFailure = const StorageFailure('Could not be saved');
    await open(tester);
    await tap(tester, find.byTooltip('Options for Cedar'));
    await tap(tester, find.text('Add to favourites'));
    expect(find.text('Could not be saved'), findsOneWidget);
    await closeMessage(tester);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    lists.playlists = [
      Playlist(id: 1, name: 'A long playlist name', songs: [gone, cedar.saved]),
      trip(const []),
    ];
    await open(tester);
    await tap(tester, find.byTooltip('Your lists'));
    expect(tester.takeException(), isNull);
    await tap(tester, find.text('New playlist'));
    expect(tester.takeException(), isNull);
    await tap(tester, find.text('Cancel'));
    await tap(tester, find.text('A long playlist name'));
    expect(tester.takeException(), isNull);
    await tap(tester, find.byTooltip('Add songs'));
    expect(tester.takeException(), isNull);
  });
}
