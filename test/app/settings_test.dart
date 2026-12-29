import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/app/app.dart';
import 'package:pureplay/app/settings/settings_screen.dart';
import 'package:pureplay/features/music/domain/entities/equaliser.dart';
import 'package:pureplay/features/music/domain/entities/lyrics.dart';
import 'package:pureplay/features/music/domain/entities/playback.dart';
import 'package:pureplay/features/music/presentation/screens/lyrics_screen.dart';
import 'package:pureplay/features/music/presentation/screens/now_playing_screen.dart';

import '../helpers/fake_player.dart';
import '../helpers/fake_sound.dart';
import '../helpers/fakes.dart';

Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

void main() {
  late FakePlayer player;
  late FakeSettings settings;
  late FakeEqualiser equaliser;
  late FakeLyrics lyrics;
  final songs = [
    song(2, 'Birch', folder: 'Notes'),
    song(1, 'Alder', artist: 'Asha'),
  ];

  setUp(() {
    player = FakePlayer();
    settings = FakeSettings();
    equaliser = FakeEqualiser();
    lyrics = FakeLyrics();
  });

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: overrides(
          access: FakeAccess(allAccess),
          music: FakeMusic(songs),
          video: FakeVideo([video(7, 'Trip.mp4')]),
          player: player,
          settings: settings,
          equaliser: equaliser,
          lyrics: lyrics,
        ),
        child: const PurePlayApp(),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.tap(what);
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) =>
      tap(tester, find.byType(BackButton));

  Future<void> openPlayer(WidgetTester tester, String title) async {
    await tap(tester, find.text(title));
    await tap(tester, find.text(title).last);
    expect(find.byType(NowPlayingScreen), findsOneWidget);
  }

  testWidgets('a hidden folder leaves the library, and comes back', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Birch'), findsOneWidget);
    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text('Hidden folders'));
    expect(find.text('Camera'), findsOneWidget);
    await tap(tester, find.text('Notes'));
    expect(settings.saved.hiddenFolders, {'Notes'});
    await back(tester);
    expect(find.text('1 folder'), findsOneWidget);
    await back(tester);
    expect(find.text('Birch'), findsNothing);
    expect(find.text('Alder'), findsOneWidget);

    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text('Hidden folders'));
    await tap(tester, find.text('Notes'));
    await back(tester);
    await back(tester);
    expect(find.text('Birch'), findsOneWidget);
  });

  testWidgets('the sleep timer pauses music', (tester) async {
    await open(tester);
    await openPlayer(tester, 'Alder');
    await tap(tester, find.byTooltip('Sleep timer'));
    await tap(tester, find.text('15 minutes'));
    expect(find.byTooltip('Sleep timer is on'), findsOneWidget);
    await tester.pump(const Duration(minutes: 14));
    expect(player.now.isPlaying, isTrue);
    await tester.pump(const Duration(minutes: 1));
    await settle(tester);
    expect(player.now.isPlaying, isFalse);
    expect(find.byTooltip('Sleep timer'), findsOneWidget);
  });

  testWidgets('the sleep timer waits for the end of a song', (tester) async {
    await open(tester);
    await openPlayer(tester, 'Alder');
    await tap(tester, find.byTooltip('Sleep timer'));
    await tap(tester, find.text('At the end of this song'));
    const length = Duration(seconds: 60);
    player.position.add(
      const PlaybackPosition(position: Duration(seconds: 59), duration: length),
    );
    await settle(tester);
    expect(player.now.isPlaying, isTrue);
    player.position.add(
      const PlaybackPosition(
        position: Duration(milliseconds: 59700),
        duration: length,
      ),
    );
    await settle(tester);
    expect(player.now.isPlaying, isFalse);
  });

  testWidgets('a sleep timer can be turned off', (tester) async {
    await open(tester);
    await openPlayer(tester, 'Alder');
    await tap(tester, find.byTooltip('Sleep timer'));
    await tap(tester, find.text('15 minutes'));
    await tap(tester, find.byTooltip('Sleep timer is on'));
    await tap(tester, find.text('Turn off'));
    await tester.pump(const Duration(minutes: 20));
    expect(player.now.isPlaying, isTrue);
  });

  testWidgets('the equaliser uses a preset, then a slider', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text('Equaliser'));
    expect(find.byType(Slider), findsNothing);
    await tap(tester, find.text('Use equaliser'));
    expect(find.text('3.6 kHz'), findsOneWidget);
    await tap(tester, find.text('Preset: Flat'));
    await tap(tester, find.text('More bass').last);
    expect(equaliser.now!.isOn, isTrue);
    expect(equaliser.now!.preset, EqualiserPreset.bass);
    expect(find.text('+6 dB'), findsOneWidget);

    await tester.drag(find.byType(Slider).last, const Offset(-900, 0));
    await settle(tester);
    expect(equaliser.now!.bands.last.gain, isNot(0));
    expect(find.text('Preset: Your own'), findsOneWidget);
  });

  testWidgets('says when the phone has no equaliser', (tester) async {
    equaliser.now = null;
    await open(tester);
    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text('Equaliser'));
    expect(find.text('This phone has no equaliser'), findsOneWidget);
  });

  testWidgets('lyrics follow the song, and a tap jumps there', (tester) async {
    lyrics.files[1] = const Lyrics(
      isTimed: true,
      lines: [
        LyricLine('One', time: Duration(seconds: 5)),
        LyricLine('Two', time: Duration(seconds: 9)),
      ],
    );
    await open(tester);
    await openPlayer(tester, 'Alder');
    await tap(tester, find.byTooltip('Lyrics'));
    player.position.add(
      const PlaybackPosition(
        position: Duration(seconds: 6),
        duration: Duration(seconds: 60),
      ),
    );
    await settle(tester);
    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style?.color;
    expect(colorOf('One'), isNot(colorOf('Two')));
    await tap(tester, find.text('Two'));
    expect(player.seeks, [const Duration(seconds: 9)]);
  });

  testWidgets('a song without lyrics gets them from a file', (tester) async {
    await open(tester);
    await openPlayer(tester, 'Alder');
    await tap(tester, find.byTooltip('Lyrics'));
    await tap(tester, find.text('Choose folder'));
    expect(find.text('No lyrics for this song in Lyrics'), findsOneWidget);
    lyrics.inPickedFile = const Lyrics(
      isTimed: false,
      lines: [LyricLine('Picked words')],
    );
    await tap(tester, find.byTooltip('Choose a lyrics file'));
    expect(find.text('Picked words'), findsOneWidget);
  });

  testWidgets('songs and videos share a queue', (tester) async {
    await open(tester);
    await tap(tester, find.text('Birch'));
    await tap(tester, find.byTooltip('Options for Trip.mp4'));
    await tap(tester, find.text('Play next'));
    expect(find.text('Plays next'), findsOneWidget);
    expect(
      [for (final song in player.now.queue) (song.title, song.isVideo)],
      [('Birch', false), ('Trip.mp4', true), ('Alder', false)],
    );
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);

    await tap(tester, find.byTooltip('Options for Birch'));
    await tap(tester, find.text('Add to queue'));
    expect(find.text('Already playing'), findsOneWidget);
    expect(player.now.queue, hasLength(3));
  });

  testWidgets('new screens fit a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    await player.playSongs(songs, startIndex: 0);
    await settle(tester);
    expect(tester.takeException(), isNull);

    SettingsScreen.open(tester.element(find.byTooltip('Next song')));
    await settle(tester);
    expect(tester.takeException(), isNull);
    Future<void> scrollTo(String text) async {
      await tester.scrollUntilVisible(
        find.text(text),
        80,
        scrollable: find.byType(Scrollable).last,
      );
      await tap(tester, find.text(text));
    }

    await scrollTo('Equaliser');
    await tap(tester, find.text('Use equaliser'));
    expect(tester.takeException(), isNull);
    await back(tester);
    await scrollTo('Hidden folders');
    expect(tester.takeException(), isNull);
    Navigator.of(
      tester.element(find.byTooltip('Next song')),
    ).push(MaterialPageRoute<void>(builder: (_) => const LyricsScreen()));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
