import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/playlist.dart';
import '../../domain/entities/saved_item.dart';
import '../notifiers/playlists_notifier.dart';
import 'playlist_dialogs.dart';

/// Lets the user pick a playlist for [song], or make a new one.
Future<void> addToPlaylist(
  BuildContext context,
  WidgetRef ref,
  SavedItem song,
) async {
  // Read first: the row that asked may be gone when the sheet closes.
  final playlists = ref.read(playlistsProvider.notifier);
  final choice = await showModalBottomSheet<_Choice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _Playlists(song: song),
  );
  if (choice == null || !context.mounted) return;
  final playlist = choice.playlist;
  if (playlist != null) return playlists.add(playlist, song);
  final name = await askPlaylistName(context, isTaken: playlists.isNameTaken);
  if (name != null) await playlists.create(name, first: song);
}

class _Choice {
  const _Choice(this.playlist);

  /// Null for a new playlist.
  final Playlist? playlist;
}

class _Playlists extends ConsumerWidget {
  const _Playlists({required this.song});

  final SavedItem song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(
      playlistsProvider.select((state) => state.value ?? const <Playlist>[]),
    );
    final text = Theme.of(context).textTheme;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: Semantics(
            header: true,
            child: Text('Add to playlist', style: text.titleMedium),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.add),
          title: Text('New playlist', style: text.bodyLarge),
          onTap: () => Navigator.of(context).pop(const _Choice(null)),
        ),
        for (final playlist in playlists)
          ListTile(
            leading: Icon(
              playlist.contains(song.id) ? Icons.check : Icons.queue_music,
            ),
            title: Text(
              playlist.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodyLarge,
            ),
            onTap: () => Navigator.of(context).pop(_Choice(playlist)),
          ),
      ],
    );
  }
}
