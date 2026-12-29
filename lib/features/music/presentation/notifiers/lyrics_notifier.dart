import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/messages/message_notifier.dart';
import '../../di/sound_providers.dart';
import '../../domain/entities/lyrics.dart';
import '../../domain/usecases/get_lyrics.dart';
import '../../domain/usecases/pick_lyrics.dart';

final lyricsProvider = FutureProvider.autoDispose
    .family<Option<Lyrics>, GetLyricsParams>((ref, params) async {
      ref.watch(lyricsFileProvider);
      // A new folder may have a file for this song.
      await ref.watch(lyricsFolderProvider.future);
      final result = await ref.watch(getLyricsProvider).call(params);
      return result.fold((failure) => throw failure, (lyrics) => lyrics);
    });

/// The name of the folder where lyrics are looked for, if one was chosen.
final lyricsFolderProvider =
    AsyncNotifierProvider<LyricsFolderNotifier, Option<String>>(
      LyricsFolderNotifier.new,
    );

class LyricsFolderNotifier extends AsyncNotifier<Option<String>> {
  @override
  Future<Option<String>> build() async {
    final result = await ref.watch(getLyricsFolderProvider).call();
    return result.fold((_) => const None(), (name) => name);
  }

  Future<void> pick() async {
    final result = await ref.read(pickLyricsFolderProvider).call();
    if (ref.mounted && _wasPicked(ref, result)) ref.invalidateSelf();
  }
}

/// Picks a lyrics file for one song. Counts the files, so that open lyrics are
/// read again after each one.
final lyricsFileProvider = NotifierProvider<LyricsFileNotifier, int>(
  LyricsFileNotifier.new,
);

class LyricsFileNotifier extends Notifier<int> {
  @override
  int build() => 0;

  Future<void> pick(int songId) async {
    final result = await ref
        .read(pickLyricsProvider)
        .call(PickLyricsParams(songId: songId));
    if (ref.mounted && _wasPicked(ref, result)) state++;
  }
}

/// Says what went wrong, if anything did.
bool _wasPicked(Ref ref, Either<Failure, bool> result) =>
    result.fold((failure) {
      ref.read(messageProvider.notifier).show(failure.message);
      return false;
    }, (isPicked) => isPicked);
