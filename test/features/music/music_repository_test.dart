import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/core/utils/media_channel.dart';
import 'package:pureplay/features/music/data/datasources/music_local_data_source.dart';
import 'package:pureplay/features/music/data/repositories/music_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final repository = MusicRepositoryImpl(MusicLocalDataSource());
  tearDown(() => messenger.setMockMethodCallHandler(mediaChannel, null));

  test('turns rows from Android into songs', () async {
    messenger.setMockMethodCallHandler(
      mediaChannel,
      (_) async => [
        {
          'id': 7,
          'title': 'دل دل پاکستان',
          'artist': null,
          'album': 'Hits',
          'albumId': 3,
          'durationMs': 236000,
          'addedAtSeconds': 1700000000,
          'folder': 'Music',
        },
      ],
    );
    final songs = (await repository.getSongs()).toNullable()!;
    expect(songs.single.title, 'دل دل پاکستان');
    expect(songs.single.artist, const None());
    expect(songs.single.album, const Some('Hits'));
    expect(songs.single.duration, const Duration(minutes: 3, seconds: 56));
  });

  test('turns an Android error into a failure', () async {
    messenger.setMockMethodCallHandler(
      mediaChannel,
      (_) async => throw PlatformException(code: 'permission'),
    );
    final result = await repository.getSongs();
    expect(result.getLeft().toNullable(), isA<PermissionFailure>());
  });

  test('a song without artwork gives None', () async {
    messenger.setMockMethodCallHandler(mediaChannel, (_) async => null);
    final result = await repository.getArtwork(
      songId: 1,
      albumId: 1,
      size: 9,
      isVideo: false,
    );
    expect(result, const Right<Failure, Option<Uint8List>>(None()));
  });
}
