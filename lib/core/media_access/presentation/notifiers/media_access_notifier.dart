import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/media_access_providers.dart';
import '../../domain/entities/library_access.dart';
import '../../domain/usecases/request_media_access.dart';

final mediaAccessProvider =
    AsyncNotifierProvider<MediaAccessNotifier, LibraryAccess>(
      MediaAccessNotifier.new,
    );

class MediaAccessNotifier extends AsyncNotifier<LibraryAccess> {
  @override
  Future<LibraryAccess> build() async {
    final result = await ref.watch(checkMediaAccessProvider).call();
    return result.fold((failure) => throw failure, (access) => access);
  }

  Future<void> request(Set<MediaKind> kinds) async {
    final result = await ref
        .read(requestMediaAccessProvider)
        .call(RequestMediaAccessParams(kinds: kinds));
    if (!ref.mounted) return;
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      AsyncData.new,
    );
  }

  /// The user may have changed access in Android's settings.
  Future<void> refresh() async {
    final before = state.value;
    final result = await ref.read(checkMediaAccessProvider).call();
    if (!ref.mounted) return;
    result.fold((_) {}, (now) {
      // A plain check can't tell "blocked" from "denied", so remember it.
      MediaAccess keepBlocked(MediaKind kind) =>
          now.of(kind) == MediaAccess.denied &&
              before?.of(kind) == MediaAccess.blocked
          ? MediaAccess.blocked
          : now.of(kind);
      state = AsyncData(
        LibraryAccess(
          audio: keepBlocked(MediaKind.audio),
          video: keepBlocked(MediaKind.video),
        ),
      );
    });
  }

  Future<void> openSettings() => ref.read(openAccessSettingsProvider).call();
}
