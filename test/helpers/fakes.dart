import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pureplay/app/lists/media_extras.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/core/media_access/di/media_access_providers.dart';
import 'package:pureplay/core/media_access/domain/entities/library_access.dart';
import 'package:pureplay/core/media_access/domain/repositories/media_access_repository.dart';
import 'package:pureplay/core/settings/di/settings_providers.dart';
import 'package:pureplay/core/settings/domain/repositories/settings_repository.dart';
import 'package:pureplay/core/utils/typedefs.dart';
import 'package:pureplay/features/music/di/music_providers.dart';
import 'package:pureplay/features/music/di/player_providers.dart';
import 'package:pureplay/features/music/di/sound_providers.dart';
import 'package:pureplay/features/music/domain/entities/song.dart';
import 'package:pureplay/features/music/domain/repositories/equaliser_repository.dart';
import 'package:pureplay/features/music/domain/repositories/lyrics_repository.dart';
import 'package:pureplay/features/music/domain/repositories/music_repository.dart';
import 'package:pureplay/features/music/domain/repositories/player_repository.dart';
import 'package:pureplay/features/playlists/di/playlists_providers.dart';
import 'package:pureplay/features/playlists/domain/repositories/saved_lists_repository.dart';
import 'package:pureplay/features/video/di/video_player_providers.dart';
import 'package:pureplay/features/video/di/video_providers.dart';
import 'package:pureplay/features/video/domain/entities/video.dart';
import 'package:pureplay/features/video/domain/repositories/screen_repository.dart';
import 'package:pureplay/features/video/domain/repositories/video_player_repository.dart';
import 'package:pureplay/features/video/domain/repositories/video_repository.dart';
import 'package:pureplay/features/video/domain/repositories/watch_history_repository.dart';

import 'fake_player.dart';
import 'fake_saved_lists.dart';
import 'fake_sound.dart';
import 'fake_video_player.dart';

const allAccess = LibraryAccess(
  audio: MediaAccess.granted,
  video: MediaAccess.granted,
);
const noAccess = LibraryAccess(
  audio: MediaAccess.denied,
  video: MediaAccess.denied,
);

Song song(
  int id,
  String title, {
  String? artist,
  String? album,
  String folder = 'Music',
  int seconds = 60,
}) => Song(
  id: id,
  title: title,
  artist: Option.fromNullable(artist),
  album: Option.fromNullable(album),
  albumId: id,
  folder: folder,
  duration: Duration(seconds: seconds),
  addedAt: DateTime(2026, 1, id),
);

Video video(int id, String name) => Video(
  id: id,
  name: name,
  folder: 'Camera',
  duration: const Duration(seconds: 134),
  sizeBytes: 48 * 1024 * 1024,
  addedAt: DateTime(2026, 1, id),
);

class FakeAccess implements MediaAccessRepository {
  FakeAccess(this.now, {this.afterRequest = allAccess});

  LibraryAccess now;
  LibraryAccess afterRequest;
  final requests = <Set<MediaKind>>[];
  int settingsOpened = 0;

  @override
  ResultFuture<LibraryAccess> check() async => Right(now);

  @override
  ResultFuture<LibraryAccess> request(Set<MediaKind> kinds) async {
    requests.add(kinds);
    return Right(now = afterRequest);
  }

  @override
  ResultFuture<Unit> openSettings() async {
    settingsOpened++;
    return const Right(unit);
  }
}

class FakeMusic implements MusicRepository {
  FakeMusic([List<Song> songs = const []]) : result = Right(songs);

  Either<Failure, List<Song>> result;
  int reads = 0;

  @override
  ResultFuture<List<Song>> getSongs() async {
    reads++;
    return result;
  }

  @override
  ResultFuture<Option<Uint8List>> getArtwork({
    required int songId,
    required int albumId,
    required int size,
    required bool isVideo,
  }) async => const Right(None());
}

class FakeVideo implements VideoRepository {
  FakeVideo([this.videos = const []]);

  final List<Video> videos;

  @override
  ResultFuture<List<Video>> getVideos() async => Right(videos);

  @override
  ResultFuture<Option<Uint8List>> getThumbnail({
    required int videoId,
    required int size,
  }) async => const Right(None());
}

List<Override> overrides({
  required MediaAccessRepository access,
  MusicRepository? music,
  VideoRepository? video,
  PlayerRepository? player,
  VideoPlayerRepository? videoPlayer,
  ScreenRepository? screen,
  WatchHistoryRepository? history,
  SavedListsRepository? lists,
  SettingsRepository? settings,
  EqualiserRepository? equaliser,
  LyricsRepository? lyrics,
}) => [
  settingsRepositoryProvider.overrideWithValue(settings ?? FakeSettings()),
  equaliserRepositoryProvider.overrideWithValue(equaliser ?? FakeEqualiser()),
  lyricsRepositoryProvider.overrideWithValue(lyrics ?? FakeLyrics()),
  ...mediaExtras,
  savedListsRepositoryProvider.overrideWithValue(lists ?? FakeSavedLists()),
  mediaAccessRepositoryProvider.overrideWithValue(access),
  musicRepositoryProvider.overrideWithValue(music ?? FakeMusic()),
  videoRepositoryProvider.overrideWithValue(video ?? FakeVideo()),
  playerRepositoryProvider.overrideWithValue(player ?? FakePlayer()),
  videoPlayerRepositoryProvider.overrideWithValue(
    videoPlayer ?? FakeVideoPlayer(),
  ),
  videoControllerProvider.overrideWithValue(null),
  screenRepositoryProvider.overrideWithValue(screen ?? FakeScreen()),
  watchHistoryRepositoryProvider.overrideWithValue(history ?? FakeHistory()),
];
