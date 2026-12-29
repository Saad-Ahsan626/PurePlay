import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../data/datasources/equaliser_data_source.dart';
import '../data/datasources/lyrics_data_source.dart';
import '../data/repositories/equaliser_repository_impl.dart';
import '../data/repositories/lyrics_repository_impl.dart';
import '../domain/repositories/equaliser_repository.dart';
import '../domain/repositories/lyrics_repository.dart';
import '../domain/usecases/get_equaliser.dart';
import '../domain/usecases/get_lyrics.dart';
import '../domain/usecases/get_lyrics_folder.dart';
import '../domain/usecases/pick_lyrics.dart';
import '../domain/usecases/pick_lyrics_folder.dart';
import '../domain/usecases/set_equaliser.dart';

/// The player also uses it, to shape the sound from the first song.
final equaliserSourceProvider = Provider((ref) {
  final source = EqualiserDataSource(getApplicationSupportDirectory);
  ref.onDispose(source.dispose);
  return source;
});

final equaliserRepositoryProvider = Provider<EqualiserRepository>(
  (ref) => EqualiserRepositoryImpl(ref.watch(equaliserSourceProvider)),
);

final lyricsRepositoryProvider = Provider<LyricsRepository>(
  (ref) => const LyricsRepositoryImpl(
    LyricsDataSource(getApplicationSupportDirectory),
  ),
);

final getEqualiserProvider = Provider(
  (ref) => GetEqualiser(ref.watch(equaliserRepositoryProvider)),
);

final setEqualiserProvider = Provider(
  (ref) => SetEqualiser(ref.watch(equaliserRepositoryProvider)),
);

final getLyricsProvider = Provider(
  (ref) => GetLyrics(ref.watch(lyricsRepositoryProvider)),
);

final pickLyricsProvider = Provider(
  (ref) => PickLyrics(ref.watch(lyricsRepositoryProvider)),
);

final getLyricsFolderProvider = Provider(
  (ref) => GetLyricsFolder(ref.watch(lyricsRepositoryProvider)),
);

final pickLyricsFolderProvider = Provider(
  (ref) => PickLyricsFolder(ref.watch(lyricsRepositoryProvider)),
);
