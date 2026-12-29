import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../data/datasources/media_session_data_source.dart';
import '../data/datasources/music_player_data_source.dart';
import '../data/datasources/saved_playback_data_source.dart';
import '../data/repositories/player_repository_impl.dart';
import '../domain/repositories/player_repository.dart';
import '../domain/usecases/add_to_queue.dart';
import '../domain/usecases/pause_playback.dart';
import '../domain/usecases/play_songs.dart';
import '../domain/usecases/remove_from_queue.dart';
import '../domain/usecases/resume_playback.dart';
import '../domain/usecases/seek_to.dart';
import '../domain/usecases/set_repeat.dart';
import '../domain/usecases/set_shuffle.dart';
import '../domain/usecases/skip_next.dart';
import '../domain/usecases/skip_previous.dart';
import '../domain/usecases/skip_to_song.dart';
import '../domain/usecases/start_player.dart';
import '../domain/usecases/watch_playback.dart';
import '../domain/usecases/watch_position.dart';
import '../domain/usecases/watch_unplayable.dart';
import 'sound_providers.dart';

/// Lives as long as the app, so music continues between screens.
final playerRepositoryProvider = Provider<PlayerRepository>((ref) {
  final source = MusicPlayerDataSource();
  final saved = SavedPlaybackDataSource(getApplicationSupportDirectory);
  final session = MediaSessionDataSource();
  ref
    ..onDispose(session.dispose)
    ..onDispose(saved.dispose)
    ..onDispose(source.dispose);
  return PlayerRepositoryImpl(
    source,
    session,
    saved,
    ref.watch(equaliserSourceProvider),
  );
});

final playSongsProvider = Provider(
  (ref) => PlaySongs(ref.watch(playerRepositoryProvider)),
);

final resumePlaybackProvider = Provider(
  (ref) => ResumePlayback(ref.watch(playerRepositoryProvider)),
);

final pausePlaybackProvider = Provider(
  (ref) => PausePlayback(ref.watch(playerRepositoryProvider)),
);

final skipNextProvider = Provider(
  (ref) => SkipNext(ref.watch(playerRepositoryProvider)),
);

final skipPreviousProvider = Provider(
  (ref) => SkipPrevious(ref.watch(playerRepositoryProvider)),
);

final skipToSongProvider = Provider(
  (ref) => SkipToSong(ref.watch(playerRepositoryProvider)),
);

final addToQueueProvider = Provider(
  (ref) => AddToQueue(ref.watch(playerRepositoryProvider)),
);

final removeFromQueueProvider = Provider(
  (ref) => RemoveFromQueue(ref.watch(playerRepositoryProvider)),
);

final seekToProvider = Provider(
  (ref) => SeekTo(ref.watch(playerRepositoryProvider)),
);

final setShuffleProvider = Provider(
  (ref) => SetShuffle(ref.watch(playerRepositoryProvider)),
);

final setRepeatProvider = Provider(
  (ref) => SetRepeat(ref.watch(playerRepositoryProvider)),
);

final watchPlaybackProvider = Provider(
  (ref) => WatchPlayback(ref.watch(playerRepositoryProvider)),
);

final watchPositionProvider = Provider(
  (ref) => WatchPosition(ref.watch(playerRepositoryProvider)),
);

final watchUnplayableProvider = Provider(
  (ref) => WatchUnplayable(ref.watch(playerRepositoryProvider)),
);

final startPlayerProvider = Provider(
  (ref) => StartPlayer(ref.watch(playerRepositoryProvider)),
);
