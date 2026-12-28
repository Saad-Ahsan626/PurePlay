import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/video_player_providers.dart';
import '../../domain/entities/watched_video.dart';
import '../../domain/usecases/save_watch_history.dart';

/// Videos that were started but not finished, by video id.
final watchHistoryProvider =
    AsyncNotifierProvider<WatchHistoryNotifier, Map<int, WatchedVideo>>(
      WatchHistoryNotifier.new,
    );

class WatchHistoryNotifier extends AsyncNotifier<Map<int, WatchedVideo>> {
  @override
  Future<Map<int, WatchedVideo>> build() async {
    final result = await ref.watch(getWatchHistoryProvider).call();
    // A damaged file only means that videos start from the beginning.
    return result.fold((_) => const {}, (history) => history);
  }

  /// A finished video is forgotten, so it starts from the beginning again.
  Future<void> record(int videoId, WatchedVideo watched) async {
    final history = {...await future}..remove(videoId);
    if (watched.isWorthContinuing) history[videoId] = watched;
    if (!ref.mounted) return;
    state = AsyncData(history);
    await ref
        .read(saveWatchHistoryProvider)
        .call(SaveWatchHistoryParams(history: history));
  }
}
