import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/media_thumbnail.dart';
import '../../../../core/widgets/media_tile.dart';
import '../../domain/entities/song.dart';
import '../../domain/usecases/get_song_artwork.dart';
import '../notifiers/song_artwork_provider.dart';

class SongTile extends StatelessWidget {
  const SongTile({super.key, required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    return MediaTile(
      leading: _Artwork(song: song),
      title: song.title,
      subtitle: song.artist.match(() => song.folder, (artist) => artist),
      duration: formatDuration(song.duration),
    );
  }
}

class _Artwork extends ConsumerWidget {
  const _Artwork({required this.song});

  static const double _side = 48;
  static const _pixels = 160;

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = GetSongArtworkParams(
      songId: song.id,
      albumId: song.albumId,
      size: _pixels,
    );
    final bytes = ref.watch(
      songArtworkProvider(params).select((art) => art.value?.toNullable()),
    );
    return MediaThumbnail(
      bytes: bytes,
      width: _side,
      height: _side,
      icon: Icons.music_note_outlined,
    );
  }
}
