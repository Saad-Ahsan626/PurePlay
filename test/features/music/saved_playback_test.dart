import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/features/music/data/datasources/saved_playback_data_source.dart';
import 'package:pureplay/features/music/data/models/saved_playback.dart';
import 'package:pureplay/features/music/domain/entities/playback.dart';

import '../../helpers/fakes.dart';

void main() {
  late Directory folder;
  late SavedPlaybackDataSource source;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('pureplay_test');
    source = SavedPlaybackDataSource(() async => folder);
  });
  tearDown(() => folder.delete(recursive: true));

  SavedPlayback playing(int songId, int seconds) => SavedPlayback(
    songs: [
      song(1, 'Alder', artist: 'Asha', album: 'Trees'),
      song(2, 'دل دل پاکستان'),
    ],
    songId: songId,
    position: Duration(seconds: seconds),
    isShuffled: true,
    repeat: RepeatSetting.all,
  );

  test('nothing saved gives nothing back', () async {
    expect(await source.read(), isNull);
  });

  test('brings back the queue, song and position', () async {
    await source.save(playing(2, 42));
    final saved = (await source.read())!;

    expect(saved.songs.map((s) => s.title), ['Alder', 'دل دل پاکستان']);
    expect(saved.songs.first.artist.toNullable(), 'Asha');
    expect(saved.songs.last.album.toNullable(), isNull);
    expect(saved.songs.first.duration, const Duration(seconds: 60));
    expect(saved.songId, 2);
    expect(saved.position, const Duration(seconds: 42));
    expect(saved.isShuffled, isTrue);
    expect(saved.repeat, RepeatSetting.all);
  });

  test('the latest save wins', () async {
    source.save(playing(1, 5)).ignore();
    await source.save(playing(2, 9));
    final saved = (await source.read())!;
    expect((saved.songId, saved.position.inSeconds), (2, 9));
  });

  test('only writes the queue again when it changed', () async {
    await source.save(playing(1, 5));
    final queue = File('${folder.path}/queue.json');
    await queue.delete();
    await source.save(playing(1, 6));
    expect(await queue.exists(), isFalse);
  });

  test('a damaged file gives nothing back', () async {
    await source.save(playing(1, 5));
    await File('${folder.path}/playback.json').writeAsString('{"songId":');
    expect(await source.read(), isNull);
  });

  test('a failed write does not stop later saves', () async {
    var isFull = true;
    source = SavedPlaybackDataSource(
      () async => isFull ? throw const FileSystemException('full') : folder,
    );
    await source.save(playing(1, 5));
    isFull = false;
    await source.save(playing(1, 6));
    expect((await source.read())!.position, const Duration(seconds: 6));
  });
}
