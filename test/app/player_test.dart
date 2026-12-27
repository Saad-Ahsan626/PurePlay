import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/app/app.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/features/music/domain/entities/playback.dart';
import 'package:pureplay/features/music/presentation/screens/now_playing_screen.dart';

import '../helpers/fake_player.dart';
import '../helpers/fakes.dart';

Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

void main() {
  late FakePlayer player;
  final songs = [
    song(3, 'Cedar', artist: 'Asha'),
    song(2, 'Birch', artist: 'Asha'),
    song(1, 'Alder', artist: 'Asha'),
  ];

  Future<void> open(WidgetTester tester) async {
    player = FakePlayer();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: overrides(
          access: FakeAccess(allAccess),
          music: FakeMusic(songs),
          player: player,
        ),
        child: const PurePlayApp(),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await settle(tester);
  }

  testWidgets('tapping a song plays the list from there', (tester) async {
    await open(tester);
    expect(find.byTooltip('Next song'), findsNothing);
    await tap(tester, find.text('Birch'));

    expect(player.now.queue.map((s) => s.title), ['Cedar', 'Birch', 'Alder']);
    expect(player.now.current?.title, 'Birch');
    expect(find.text('Birch'), findsNWidgets(2)); // The list and mini player.

    await tap(tester, find.byTooltip('Pause'));
    expect(player.now.isPlaying, isFalse);
    await tap(tester, find.byTooltip('Next song'));
    expect(player.now.current?.title, 'Alder');
  });

  testWidgets('search results become the queue', (tester) async {
    await open(tester);
    await tap(tester, find.text('See all').first);
    await tester.enterText(find.byType(TextField), 'cedar');
    await settle(tester);
    await tap(tester, find.text('Cedar'));
    expect(player.now.queue.map((s) => s.title), ['Cedar']);
  });

  testWidgets('tapping the playing song opens the player', (tester) async {
    await open(tester);
    await tap(tester, find.text('Birch'));
    await tap(tester, find.text('Birch').first);

    expect(find.byType(NowPlayingScreen), findsOneWidget);
    expect(find.text('Playing from Music'), findsOneWidget);

    await tap(tester, find.byTooltip('Shuffle is off'));
    expect(player.now.isShuffled, isTrue);
    await tap(tester, find.byTooltip('Repeat is off'));
    await tap(tester, find.byTooltip('Repeating all songs'));
    expect(player.now.repeat, RepeatSetting.one);
    await tap(tester, find.byTooltip('Repeating this song'));
    expect(player.now.repeat, RepeatSetting.off);
  });

  testWidgets('queue can jump to a song and remove one', (tester) async {
    await open(tester);
    await tap(tester, find.text('Cedar'));
    await tap(tester, find.text('Cedar').first);
    await tap(tester, find.byTooltip('Queue'));

    expect(find.byTooltip('Remove Cedar from queue'), findsNothing);
    await tap(tester, find.byTooltip('Remove Birch from queue'));
    expect(player.now.queue.map((s) => s.title), ['Cedar', 'Alder']);
    await tap(tester, find.text('Alder'));
    expect(player.now.current?.title, 'Alder');
  });

  testWidgets('says when a file is broken or the player fails', (tester) async {
    await open(tester);
    await tap(tester, find.text('Cedar'));
    player.unplayable.add(songs.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text("This file can't be played"), findsOneWidget);

    player.failure = const MediaFailure('The player could not do that');
    await tester.tap(find.byTooltip('Next song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('The player could not do that'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(find.text('The player could not do that'), findsNothing);
  });

  testWidgets('player fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    await player.playSongs(songs, startIndex: 0);
    await settle(tester);
    expect(tester.takeException(), isNull);
    NowPlayingScreen.open(tester.element(find.byTooltip('Next song')));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tap(tester, find.byTooltip('Queue'));
    expect(tester.takeException(), isNull);
  });
}
