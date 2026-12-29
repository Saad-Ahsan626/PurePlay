import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/media_tile.dart';
import '../../domain/entities/song.dart';
import '../notifiers/player_notifier.dart';
import '../song_extras.dart';
import 'song_artwork.dart';

class SongTile extends ConsumerWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.action,
  });

  final Song song;
  final VoidCallback onTap;

  /// The button at the end. Without one, `app` puts its menu there.
  final Widget? action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MediaTile(
      leading: SongArtwork(song: song),
      title: song.title,
      subtitle: song.byline,
      duration: formatDuration(song.duration),
      isCurrent: ref.watch(
        playerProvider.select((player) => player.current?.id == song.id),
      ),
      onTap: onTap,
      action: action ?? ref.watch(songMenuProvider)?.call(song),
    );
  }
}

extension SongByline on Song {
  /// The artist, or the folder when the file has no artist.
  String get byline => artist.match(() => folder, (name) => name);
}
