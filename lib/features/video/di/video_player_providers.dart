import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/storage/json_file.dart';
import '../data/datasources/screen_data_source.dart';
import '../data/datasources/subtitle_data_source.dart';
import '../data/datasources/video_player_data_source.dart';
import '../data/repositories/screen_repository_impl.dart';
import '../data/repositories/video_player_repository_impl.dart';
import '../data/repositories/watch_history_repository_impl.dart';
import '../domain/repositories/screen_repository.dart';
import '../domain/repositories/video_player_repository.dart';
import '../domain/repositories/watch_history_repository.dart';
import '../domain/usecases/add_subtitle.dart';
import '../domain/usecases/get_screen_level.dart';
import '../domain/usecases/get_watch_history.dart';
import '../domain/usecases/open_small_window.dart';
import '../domain/usecases/open_video.dart';
import '../domain/usecases/pause_video.dart';
import '../domain/usecases/play_video.dart';
import '../domain/usecases/reset_brightness.dart';
import '../domain/usecases/save_watch_history.dart';
import '../domain/usecases/seek_video.dart';
import '../domain/usecases/select_audio.dart';
import '../domain/usecases/select_subtitle.dart';
import '../domain/usecases/set_screen_level.dart';
import '../domain/usecases/set_small_window.dart';
import '../domain/usecases/set_video_speed.dart';
import '../domain/usecases/watch_small_window.dart';
import '../domain/usecases/watch_video_playback.dart';
import '../domain/usecases/watch_video_position.dart';

final _screenSourceProvider = Provider((ref) => ScreenDataSource());

/// A player for one screen. It goes away when the screen does.
final _videoPlayerSourceProvider = Provider.autoDispose((ref) {
  final source = VideoPlayerDataSource(ref.watch(_screenSourceProvider));
  ref.onDispose(source.dispose);
  return source;
});

final videoPlayerRepositoryProvider =
    Provider.autoDispose<VideoPlayerRepository>(
      (ref) => VideoPlayerRepositoryImpl(
        ref.watch(_videoPlayerSourceProvider),
        const SubtitleDataSource(getApplicationSupportDirectory),
      ),
    );

/// Only for the widget that draws the picture. Null in tests.
final videoControllerProvider = Provider.autoDispose<VideoController?>(
  (ref) => ref.watch(_videoPlayerSourceProvider).controller,
);

final screenRepositoryProvider = Provider<ScreenRepository>(
  (ref) => ScreenRepositoryImpl(ref.watch(_screenSourceProvider)),
);

final watchHistoryRepositoryProvider = Provider<WatchHistoryRepository>(
  (ref) => WatchHistoryRepositoryImpl(
    const JsonFile(getApplicationSupportDirectory, 'watched.json'),
  ),
);

final openVideoProvider = Provider.autoDispose(
  (ref) => OpenVideo(ref.watch(videoPlayerRepositoryProvider)),
);

final playVideoProvider = Provider.autoDispose(
  (ref) => PlayVideo(ref.watch(videoPlayerRepositoryProvider)),
);

final pauseVideoProvider = Provider.autoDispose(
  (ref) => PauseVideo(ref.watch(videoPlayerRepositoryProvider)),
);

final seekVideoProvider = Provider.autoDispose(
  (ref) => SeekVideo(ref.watch(videoPlayerRepositoryProvider)),
);

final setVideoSpeedProvider = Provider.autoDispose(
  (ref) => SetVideoSpeed(ref.watch(videoPlayerRepositoryProvider)),
);

final selectAudioProvider = Provider.autoDispose(
  (ref) => SelectAudio(ref.watch(videoPlayerRepositoryProvider)),
);

final selectSubtitleProvider = Provider.autoDispose(
  (ref) => SelectSubtitle(ref.watch(videoPlayerRepositoryProvider)),
);

final addSubtitleProvider = Provider.autoDispose(
  (ref) => AddSubtitle(ref.watch(videoPlayerRepositoryProvider)),
);

final watchVideoPlaybackProvider = Provider.autoDispose(
  (ref) => WatchVideoPlayback(ref.watch(videoPlayerRepositoryProvider)),
);

final watchVideoPositionProvider = Provider.autoDispose(
  (ref) => WatchVideoPosition(ref.watch(videoPlayerRepositoryProvider)),
);

final getScreenLevelProvider = Provider(
  (ref) => GetScreenLevel(ref.watch(screenRepositoryProvider)),
);

final setScreenLevelProvider = Provider(
  (ref) => SetScreenLevel(ref.watch(screenRepositoryProvider)),
);

final resetBrightnessProvider = Provider(
  (ref) => ResetBrightness(ref.watch(screenRepositoryProvider)),
);

final watchSmallWindowProvider = Provider(
  (ref) => WatchSmallWindow(ref.watch(screenRepositoryProvider)),
);

final setSmallWindowProvider = Provider(
  (ref) => SetSmallWindow(ref.watch(screenRepositoryProvider)),
);

final openSmallWindowProvider = Provider(
  (ref) => OpenSmallWindow(ref.watch(screenRepositoryProvider)),
);

final getWatchHistoryProvider = Provider(
  (ref) => GetWatchHistory(ref.watch(watchHistoryRepositoryProvider)),
);

final saveWatchHistoryProvider = Provider(
  (ref) => SaveWatchHistory(ref.watch(watchHistoryRepositoryProvider)),
);
