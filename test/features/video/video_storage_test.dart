import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/core/storage/json_file.dart';
import 'package:pureplay/features/video/data/datasources/screen_data_source.dart';
import 'package:pureplay/features/video/data/datasources/subtitle_data_source.dart';
import 'package:pureplay/core/files/text_file.dart';
import 'package:pureplay/features/video/data/repositories/screen_repository_impl.dart';
import 'package:pureplay/features/video/data/repositories/watch_history_repository_impl.dart';
import 'package:pureplay/features/video/domain/entities/video_playback.dart';
import 'package:pureplay/features/video/domain/entities/watched_video.dart';
import 'package:pureplay/features/video/domain/repositories/screen_repository.dart';
import 'package:pureplay/features/video/presentation/track_names.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  setUp(() async {
    folder = await Directory.systemTemp.createTemp('pureplay_test');
  });
  tearDown(() => folder.delete(recursive: true));

  WatchedVideo watched(int position, [int duration = 100]) => WatchedVideo(
    position: Duration(seconds: position),
    duration: Duration(seconds: duration),
  );

  test('watched videos come back', () async {
    final file = JsonFile(() async => folder, 'watched.json');
    final repository = WatchHistoryRepositoryImpl(file);
    expect((await repository.getHistory()).toNullable(), isEmpty);
    repository.saveHistory({7: watched(10)}).ignore();
    await repository.saveHistory({7: watched(20), 8: watched(30)});
    final saved = (await repository.getHistory()).toNullable()!;
    expect(saved[7]!.position.inSeconds, 20);
    expect(saved.keys, [7, 8]);
  });

  test('a damaged history is a storage failure', () async {
    await File('${folder.path}/watched.json').writeAsString('[{"videoId":');
    final repository = WatchHistoryRepositoryImpl(
      JsonFile(() async => folder, 'watched.json'),
    );
    final failure = (await repository.getHistory()).getLeft().toNullable();
    expect(failure, isA<StorageFailure>());
  });

  test('only continues a video in the middle', () {
    expect(watched(2).isWorthContinuing, isFalse);
    expect(watched(50).isWorthContinuing, isTrue);
    expect(watched(97).isWorthContinuing, isFalse);
    expect(watched(0, 0).isWorthContinuing, isFalse);
  });

  test('a picked subtitle file is kept for its video', () async {
    final source = SubtitleDataSource(() async => folder);
    await source.save(7, const TextFile(name: 'Film.SRT', text: 'دوسری'));
    expect((await source.read(7))!.text, 'دوسری');
    expect(await source.read(8), isNull);
    await File('${folder.path}/subtitle_7.json').writeAsString('{');
    expect(await source.read(7), isNull);
  });

  test('only subtitle files are supported', () {
    bool isSupported(String name) =>
        TextFile(name: name, text: 'Hello').endsWithAny(const ['.srt']);
    expect(isSupported('Film.SRT'), isTrue);
    expect(isSupported('Film.mp4'), isFalse);
    expect(
      const TextFile(name: 'a.srt', text: '').endsWithAny(const ['.srt']),
      isFalse,
    );
  });

  test('a refused volume change is a failure', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('pureplay/screen'),
          (_) async => throw PlatformException(code: 'screen'),
        );
    final repository = ScreenRepositoryImpl(ScreenDataSource());
    final result = await repository.setLevel(ScreenLevel.volume, 1);
    expect(result.getLeft().toNullable(), isA<MediaFailure>());
  });

  test('tracks get readable names', () {
    String name(MediaTrack track) => trackName(track, number: 3);
    expect(name(const MediaTrack(id: '1')), 'Track 3');
    expect(name(const MediaTrack(id: '1', language: 'urd')), 'Urdu');
    expect(name(const MediaTrack(id: '1', language: 'xyz')), 'XYZ');
    expect(name(const MediaTrack(id: '1', title: 'Film.srt')), 'Film.srt');
    expect(
      name(const MediaTrack(id: '1', language: 'eng', title: 'English')),
      'English',
    );
  });
}
