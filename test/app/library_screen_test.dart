import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/app/app.dart';
import 'package:pureplay/core/media_access/domain/entities/library_access.dart';
import 'package:pureplay/features/music/domain/entities/song.dart';
import 'package:pureplay/features/video/domain/entities/video.dart';

import '../helpers/fakes.dart';

/// Also waits for artwork, which loads after a short delay.
Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

void main() {
  Future<void> open(
    WidgetTester tester,
    FakeAccess access, {
    List<Song> songs = const [],
    List<Video> videos = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: overrides(
          access: access,
          music: FakeMusic(songs),
          video: FakeVideo(videos),
        ),
        child: const PurePlayApp(),
      ),
    );
    await settle(tester);
  }

  testWidgets('asks once for both kinds, then shows both sections', (
    tester,
  ) async {
    final access = FakeAccess(noAccess);
    await open(tester, access, songs: [song(1, 'Tune')]);

    expect(find.text('Songs'), findsNothing);
    await tester.tap(find.text('Allow access'));
    await settle(tester);

    expect(access.requests, [
      {MediaKind.audio, MediaKind.video},
    ]);
    expect(find.text('Tune'), findsOneWidget);
    expect(find.text('No videos found on this phone'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Songs')).dy,
      lessThan(tester.getTopLeft(find.text('Videos')).dy),
    );
  });

  testWidgets('music still works when videos are refused', (tester) async {
    await open(
      tester,
      FakeAccess(
        const LibraryAccess(
          audio: MediaAccess.granted,
          video: MediaAccess.denied,
        ),
      ),
      songs: [song(1, 'Tune')],
    );
    expect(find.text('Tune'), findsOneWidget);
    expect(find.textContaining('access to your videos'), findsOneWidget);
  });

  testWidgets('blocked access leads to settings', (tester) async {
    final access = FakeAccess(
      const LibraryAccess(
        audio: MediaAccess.blocked,
        video: MediaAccess.blocked,
      ),
    );
    await open(tester, access);
    await tester.tap(find.text('Open settings'));
    expect(access.settingsOpened, 1);
  });

  testWidgets('says when only selected videos are shared', (tester) async {
    await open(
      tester,
      FakeAccess(
        const LibraryAccess(
          audio: MediaAccess.granted,
          video: MediaAccess.limited,
        ),
      ),
      videos: [video(1, 'Hill trip.mp4')],
    );
    expect(find.text('Showing only the videos you selected'), findsOneWidget);
    expect(find.text('Camera, 48 MB'), findsOneWidget);
  });

  testWidgets('shows five songs, and the rest after See all', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(
      tester,
      FakeAccess(allAccess),
      songs: [for (var i = 9; i > 0; i--) song(i, 'Track $i')],
    );
    expect(find.textContaining('Track'), findsNWidgets(5));

    await tester.tap(find.text('See all'));
    await settle(tester);
    expect(find.textContaining('Track'), findsNWidgets(9));

    await tester.enterText(find.byType(TextField), 'track 3');
    await settle(tester);
    expect(find.text('Track 3'), findsOneWidget);
    expect(find.text('Track 4'), findsNothing);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(
      tester,
      FakeAccess(allAccess),
      songs: [song(1, 'A very long song title that goes on and on')],
      videos: [video(1, 'A very long video name that goes on.mp4')],
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('See all').first);
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
