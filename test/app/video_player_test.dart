import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:pureplay/app/app.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/features/music/domain/entities/playback.dart';
import 'package:pureplay/features/video/domain/entities/watched_video.dart';
import 'package:pureplay/features/video/domain/repositories/screen_repository.dart';
import 'package:pureplay/features/video/presentation/screens/video_player_screen.dart';

import '../helpers/fake_player.dart';
import '../helpers/fake_video_player.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeVideoPlayer player;
  late FakePlayer music;
  late FakeScreen screen;
  late FakeHistory history;
  late List<Object?> turns;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await settle(tester);
  }

  Future<void> openLibrary(
    WidgetTester tester, {
    Map<int, WatchedVideo> watched = const {},
    FakeVideoPlayer? fake,
  }) async {
    turns = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setPreferredOrientations') {
          turns.add(call.arguments);
        }
        return null;
      },
    );
    player = fake ?? FakeVideoPlayer();
    music = FakePlayer();
    screen = FakeScreen();
    history = FakeHistory(watched);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: overrides(
          access: FakeAccess(allAccess),
          music: FakeMusic([song(1, 'Alder')]),
          video: FakeVideo([video(7, 'Trip.mp4')]),
          player: music,
          videoPlayer: player,
          screen: screen,
          history: history,
        ),
        child: const PurePlayApp(),
      ),
    );
    await settle(tester);
  }

  Future<void> openVideo(WidgetTester tester) =>
      tap(tester, find.text('Trip.mp4'));

  Future<void> close(WidgetTester tester) =>
      tap(tester, find.byType(BackButton));

  testWidgets('plays from the start and hides its controls', (tester) async {
    await openLibrary(tester);
    await openVideo(tester);
    expect(player.openedFrom, Duration.zero);
    expect(turns.last, [
      'DeviceOrientation.landscapeLeft',
      'DeviceOrientation.landscapeRight',
    ]);
    expect(find.byTooltip('Pause'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byTooltip('Pause'), findsNothing);

    await tester.tapAt(const Offset(400, 200));
    await settle(tester);
    await tap(tester, find.byTooltip('Pause'));
    await tester.pump(const Duration(seconds: 5));
    expect(find.byTooltip('Play'), findsOneWidget); // Stays while paused.
    await close(tester);
    expect(turns.last, isEmpty);
    expect(screen.resets, 1);
  });

  testWidgets('a tall video keeps the screen upright', (tester) async {
    await openLibrary(tester, fake: FakeVideoPlayer(isWide: false));
    await openVideo(tester);
    expect(turns.last, ['DeviceOrientation.portraitUp']);
    await close(tester);
  });

  testWidgets('continues where it stopped and shows it in the list', (
    tester,
  ) async {
    await openLibrary(
      tester,
      watched: const {
        7: WatchedVideo(
          position: Duration(seconds: 67),
          duration: Duration(seconds: 134),
        ),
      },
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await openVideo(tester);
    expect(player.openedFrom, const Duration(seconds: 67));
    expect(find.text('Continuing from 1:07'), findsOneWidget);
    player.at(100);
    await settle(tester);
    await close(tester);
    expect(history.saved[7]!.position, const Duration(seconds: 100));
  });

  testWidgets('a slow file keeps its controls until it starts', (tester) async {
    await openLibrary(
      tester,
      fake: FakeVideoPlayer()..isLoading = true,
      watched: const {
        7: WatchedVideo(
          position: Duration(seconds: 67),
          duration: Duration(seconds: 134),
        ),
      },
    );
    await openVideo(tester);
    await tester.pump(const Duration(seconds: 10));
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await player.load();
    await settle(tester);
    expect(find.text('Continuing from 1:07'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.byTooltip('Pause'), findsNothing);
  });

  testWidgets('a finished video starts again next time', (tester) async {
    await openLibrary(
      tester,
      watched: const {
        7: WatchedVideo(
          position: Duration(seconds: 67),
          duration: Duration(seconds: 134),
        ),
      },
    );
    await openVideo(tester);
    player.at(134);
    await player.finish();
    await settle(tester);
    expect(find.byTooltip('Play again'), findsOneWidget);
    expect(history.saved, isEmpty);
    await close(tester);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('double taps skip and add up', (tester) async {
    await openLibrary(tester);
    await openVideo(tester);
    player.at(60);
    await tester.pump(const Duration(seconds: 3)); // Controls are gone.
    Future<void> doubleTap(double x) async {
      await tester.tapAt(Offset(x, 200));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(Offset(x, 200));
      await tester.pump(const Duration(milliseconds: 60));
    }

    await doubleTap(700);
    await doubleTap(700);
    await doubleTap(100);
    expect(player.seeks.map((s) => s.inSeconds), [70, 80, 70]);
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('swipes change brightness and volume', (tester) async {
    await openLibrary(tester);
    await openVideo(tester);
    await tester.pump(const Duration(seconds: 3));
    Future<void> swipe(double x, double by) async {
      final finger = await tester.startGesture(Offset(x, 300));
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(Offset(0, by / 6));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await finger.up();
      await tester.pump();
    }

    await swipe(100, -200);
    expect(screen.levels[ScreenLevel.brightness], greaterThan(0.6));
    expect(screen.levels[ScreenLevel.volume], 0.5);
    await swipe(700, 200);
    expect(screen.levels[ScreenLevel.volume], lessThan(0.4));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('chooses speed, audio and subtitles', (tester) async {
    await openLibrary(tester);
    await openVideo(tester);
    await tap(tester, find.byTooltip('Pause'));
    await tap(tester, find.text('1x'));
    await tap(tester, find.text('1.5x'));
    expect(player.now.speed, 1.5);

    await tap(tester, find.byTooltip('Subtitles and audio'));
    await tap(tester, find.text('Track 1'));
    expect(player.now.subtitleId, '1');
    await tap(tester, find.byTooltip('Subtitles and audio'));
    await tap(tester, find.text('Off'));
    expect(player.now.subtitleId, isNull);

    await tap(tester, find.byTooltip('Subtitles and audio'));
    await tester.scrollUntilVisible(
      find.text('Urdu, Commentary'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Urdu, Commentary'));
    expect(player.now.audioId, '2');

    player.picked = const Left(MediaFailure('Choose an SRT subtitle file'));
    await tap(tester, find.byTooltip('Subtitles and audio'));
    await tap(tester, find.text('Choose a subtitle file'));
    expect(find.text('Choose an SRT subtitle file'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('says when a file is broken', (tester) async {
    await openLibrary(tester, fake: FakeVideoPlayer(isBroken: true));
    await openVideo(tester);
    expect(find.text("This file can't be played"), findsOneWidget);
    await close(tester);
    expect(find.byType(VideoPlayerScreen), findsNothing);
  });

  testWidgets('the small window shows only the picture', (tester) async {
    await openLibrary(tester);
    await openVideo(tester);
    expect(screen.window?.whenLeaving, isTrue);
    expect(screen.window!.width, greaterThan(screen.window!.height));
    await tap(tester, find.byTooltip('Small window'));
    expect(find.byTooltip('Small window'), findsNothing);
    expect(find.byTooltip('Pause'), findsNothing);
    expect(player.now.isPlaying, isTrue);

    screen.small.add(false);
    await settle(tester);
    screen.allowsSmallWindow = false;
    if (find.byTooltip('Small window').evaluate().isEmpty) {
      await tester.tapAt(const Offset(400, 200));
      await settle(tester);
    }
    await tap(tester, find.byTooltip('Small window'));
    expect(find.text('Not allowed'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the sleep timer pauses a video', (tester) async {
    await openLibrary(tester);
    await openVideo(tester);
    await tap(tester, find.byTooltip('Sleep timer'));
    expect(find.text('At the end of this song'), findsNothing);
    await tap(tester, find.text('15 minutes'));
    await tester.pump(const Duration(minutes: 15));
    await settle(tester);
    expect(player.now.isPlaying, isFalse);
  });

  testWidgets('a video in the queue can be watched from there', (tester) async {
    await openLibrary(tester);
    await tap(tester, find.byTooltip('Options for Trip.mp4'));
    await tap(tester, find.text('Play next'));
    expect(music.now.current?.isVideo, isTrue);
    expect(music.now.isPlaying, isTrue);
    await tap(tester, find.text('Trip.mp4').last);
    music.position.add(
      const PlaybackPosition(
        position: Duration(seconds: 40),
        duration: Duration(seconds: 134),
      ),
    );
    await settle(tester);
    await tap(tester, find.byTooltip('Watch this video'));
    expect(player.openedFrom, const Duration(seconds: 40));
    expect(music.now.isPlaying, isFalse);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('music and video never play together', (tester) async {
    await openLibrary(tester);
    await tap(tester, find.text('Alder'));
    expect(music.now.isPlaying, isTrue);
    await openVideo(tester);
    expect(music.now.isPlaying, isFalse);
    expect(player.now.isPlaying, isTrue);
    await music.resume(); // Such as from the notification.
    await settle(tester);
    expect(player.now.isPlaying, isFalse);
    expect(music.now.isPlaying, isTrue);
  });

  for (final size in const [Size(320, 568), Size(568, 320)]) {
    testWidgets('fits a small phone with large text at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openLibrary(tester);
      VideoPlayerScreen.open(
        tester.element(find.byType(Scaffold)),
        video(7, 'A very long name for a film from last summer.mp4'),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      await tap(tester, find.byTooltip('Pause'));
      await tap(tester, find.byTooltip('Subtitles and audio'));
      expect(tester.takeException(), isNull);
    });
  }
}
