import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/music_repository.dart';

class GetSongArtwork
    extends UseCaseWithParams<Option<Uint8List>, GetSongArtworkParams> {
  const GetSongArtwork(this._repository);

  final MusicRepository _repository;

  @override
  ResultFuture<Option<Uint8List>> call(GetSongArtworkParams params) =>
      _repository.getArtwork(
        songId: params.songId,
        albumId: params.albumId,
        size: params.size,
        isVideo: params.isVideo,
      );
}

class GetSongArtworkParams {
  const GetSongArtworkParams({
    required this.songId,
    required this.albumId,
    required this.size,
    this.isVideo = false,
  });

  final int songId;
  final int albumId;
  final int size;
  final bool isVideo;

  @override
  bool operator ==(Object other) =>
      other is GetSongArtworkParams &&
      other.songId == songId &&
      other.albumId == albumId &&
      other.size == size &&
      other.isVideo == isVideo;

  @override
  int get hashCode => Object.hash(songId, albumId, size, isVideo);
}
