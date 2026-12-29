import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/media_access/presentation/notifiers/media_access_notifier.dart';
import '../../../../core/settings/presentation/notifiers/settings_notifier.dart';
import '../../di/video_providers.dart';
import '../../domain/entities/video.dart';

/// Every video on the phone.
final videosProvider = AsyncNotifierProvider<VideosNotifier, List<Video>>(
  VideosNotifier.new,
);

/// The videos of the library, without hidden folders.
final shownVideosProvider = Provider<AsyncValue<List<Video>>>(
  (ref) =>
      ref.withoutHidden(ref.watch(videosProvider), (video) => video.folder),
);

class VideosNotifier extends AsyncNotifier<List<Video>> {
  @override
  Future<List<Video>> build() async {
    final getVideos = ref.watch(getVideosProvider);
    final access = await ref.watch(
      mediaAccessProvider.selectAsync((access) => access.video),
    );
    if (!access.canRead) throw const PermissionFailure('No access to videos');
    final result = await getVideos();
    return result.fold((failure) => throw failure, (videos) => videos);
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
