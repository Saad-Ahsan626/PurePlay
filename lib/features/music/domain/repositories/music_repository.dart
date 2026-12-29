import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';
import '../entities/song.dart';

abstract interface class MusicRepository {
  /// Newest first.
  ResultFuture<List<Song>> getSongs();

  /// `None` when the song has no artwork.
  ResultFuture<Option<Uint8List>> getArtwork({
    required int songId,
    required int albumId,
    required int size,
    required bool isVideo,
  });
}
