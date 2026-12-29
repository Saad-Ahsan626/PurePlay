import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/features/music/data/datasources/lyrics_data_source.dart';
import 'package:pureplay/features/music/data/models/lrc_parser.dart';
import 'package:pureplay/features/music/data/repositories/lyrics_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads times, repeated lines and the offset', () {
    final lyrics = parseLrc(
      '[ar:Asha]\r\n[offset:+500]\r\n'
      '[00:10.5][00:30.50]Chorus\r\n[00:20]<00:20.10>Verse <00:21.00>one\r\n'
      '[01:00.250]',
    );
    expect(lyrics.isTimed, isTrue);
    expect(
      [for (final line in lyrics.lines) (line.time.inMilliseconds, line.text)],
      [(10000, 'Chorus'), (19500, 'Verse one'), (30000, 'Chorus'), (59750, '')],
    );
    expect(lyrics.indexAt(const Duration(seconds: 5)), -1);
    expect(lyrics.indexAt(const Duration(seconds: 25)), 1);
    expect(lyrics.indexAt(const Duration(minutes: 9)), 3);
  });

  test('keeps text without times as plain lines', () {
    final lyrics = parseLrc('\n[ti:Song]\nOne\n\nTwo\n\n');
    expect(lyrics.isTimed, isFalse);
    expect([for (final line in lyrics.lines) line.text], ['One', '', 'Two']);
    expect(lyrics.indexAt(const Duration(seconds: 5)), -1);
    expect(parseLrc('  \n').lines, isEmpty);
  });

  group('files', () {
    late Directory folder;
    late LyricsRepositoryImpl repository;
    late Map<String, Object?> answers;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('pureplay_lyrics');
      addTearDown(() => folder.delete(recursive: true));
      repository = LyricsRepositoryImpl(LyricsDataSource(() async => folder));
      answers = {};
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('pureplay/files'),
            (call) async => answers[call.method],
          );
    });

    Future<String?> firstLine() async {
      final result = await repository.getLyrics(songId: 1, title: 'A');
      return result
          .getOrElse((failure) => throw failure)
          .toNullable()
          ?.lines
          .first
          .text;
    }

    test('a picked file comes before the folder', () async {
      expect(await firstLine(), isNull);
      answers['findLyrics'] = '[00:01]From the folder';
      expect(await firstLine(), 'From the folder');

      answers['pickText'] = {'name': 'a.LRC', 'text': '[00:01]Picked'};
      final picked = await repository.pickLyrics(songId: 1);
      expect(picked.getOrElse((_) => false), isTrue);
      expect(await firstLine(), 'Picked');
    });

    test('refuses other files, and nothing happens without a file', () async {
      answers['pickText'] = {'name': 'a.mp3', 'text': 'x'};
      final refused = await repository.pickLyrics(songId: 1);
      expect(
        refused.getLeft().toNullable()?.message,
        'Choose an LRC lyrics file',
      );
      answers['pickText'] = null;
      final none = await repository.pickLyrics(songId: 1);
      expect(none.getOrElse((_) => true), isFalse);
      expect(await firstLine(), isNull);
    });
  });
}
