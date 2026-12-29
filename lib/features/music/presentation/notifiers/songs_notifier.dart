import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/media_access/presentation/notifiers/media_access_notifier.dart';
import '../../../../core/settings/presentation/notifiers/settings_notifier.dart';
import '../../di/music_providers.dart';
import '../../domain/entities/song.dart';

/// Every song on the phone.
final songsProvider = AsyncNotifierProvider<SongsNotifier, List<Song>>(
  SongsNotifier.new,
);

/// The songs of the library, without hidden folders.
final shownSongsProvider = Provider<AsyncValue<List<Song>>>(
  (ref) => ref.withoutHidden(ref.watch(songsProvider), (song) => song.folder),
);

class SongsNotifier extends AsyncNotifier<List<Song>> {
  @override
  Future<List<Song>> build() async {
    final getSongs = ref.watch(getSongsProvider);
    final access = await ref.watch(
      mediaAccessProvider.selectAsync((access) => access.audio),
    );
    if (!access.canRead) throw const PermissionFailure('No access to music');
    final result = await getSongs();
    return result.fold((failure) => throw failure, (songs) => songs);
  }

  Future<void> scanAgain() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Failure {
      // The state already holds the failure for the screen to show.
    }
  }
}
