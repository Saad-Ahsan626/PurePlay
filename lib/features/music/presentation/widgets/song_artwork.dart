import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/media_thumbnail.dart';
import '../../domain/entities/song.dart';
import '../../domain/usecases/get_song_artwork.dart';
import '../notifiers/song_artwork_provider.dart';

class SongArtwork extends ConsumerWidget {
  const SongArtwork({super.key, required this.song, this.side = 48})
    : _pixels = 160,
      _radius = AppRadius.thumbnail;

  const SongArtwork.large({super.key, required this.song, required this.side})
    : _pixels = 800,
      _radius = AppRadius.card;

  final Song song;
  final double side;
  final int _pixels;
  final double _radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = GetSongArtworkParams(
      songId: song.id,
      albumId: song.albumId,
      size: _pixels,
      isVideo: song.isVideo,
    );
    final bytes = ref.watch(
      songArtworkProvider(params).select((art) => art.value?.toNullable()),
    );
    return MediaThumbnail(
      bytes: bytes,
      width: side,
      height: side,
      radius: _radius,
      icon: song.isVideo ? Icons.videocam_outlined : Icons.music_note_outlined,
    );
  }
}
