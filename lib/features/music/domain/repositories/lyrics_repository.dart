import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';
import '../entities/lyrics.dart';

abstract interface class LyricsRepository {
  /// `None` when there is no file for this song.
  ResultFuture<Option<Lyrics>> getLyrics({
    required int songId,
    required String title,
  });

  /// Lets the user pick a file for one song. False when they picked nothing.
  ResultFuture<bool> pickLyrics({required int songId});

  /// The name of the folder where lyrics are looked for.
  ResultFuture<Option<String>> getFolder();

  /// Lets the user pick that folder. False when they picked nothing.
  ResultFuture<bool> pickFolder();
}
