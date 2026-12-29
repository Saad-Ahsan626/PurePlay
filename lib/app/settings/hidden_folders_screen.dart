import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/presentation/notifiers/settings_notifier.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/message_card.dart';
import '../../features/music/presentation/notifiers/songs_notifier.dart';
import '../../features/music/presentation/widgets/mini_player.dart';
import '../../features/video/presentation/notifiers/videos_notifier.dart';

typedef _Folder = ({String name, int songs, int videos});

/// Every folder with songs or videos, by name. Folders that are hidden but
/// empty now are listed too, so they can be shown again.
final _foldersProvider = Provider.autoDispose<List<_Folder>>((ref) {
  final songs = <String, int>{};
  final videos = <String, int>{};
  for (final song in ref.watch(songsProvider).value ?? const []) {
    songs.update(song.folder, (count) => count + 1, ifAbsent: () => 1);
  }
  for (final video in ref.watch(videosProvider).value ?? const []) {
    videos.update(video.folder, (count) => count + 1, ifAbsent: () => 1);
  }
  final hidden = ref.watch(settingsProvider).value?.hiddenFolders ?? const {};
  final names = {...songs.keys, ...videos.keys, ...hidden}.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return [
    for (final name in names)
      (name: name, songs: songs[name] ?? 0, videos: videos[name] ?? 0),
  ];
});

class HiddenFoldersScreen extends ConsumerWidget {
  const HiddenFoldersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folders = ref.watch(_foldersProvider);
    const side = EdgeInsets.symmetric(horizontal: AppSpacing.lg);
    return Scaffold(
      bottomNavigationBar: const MiniPlayer(),
      appBar: AppBar(title: const Text('Hidden folders')),
      body: folders.isEmpty
          ? const Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: side,
                child: MessageCard(message: 'No folders found on this phone'),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              itemCount: folders.length + 1,
              itemBuilder: (context, index) => index == 0
                  ? Padding(
                      padding: side.copyWith(bottom: AppSpacing.sm),
                      child: Text(
                        'Turn on a folder to leave it out of your library. '
                        'The files stay on your phone, and in your playlists',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  : _FolderRow(folder: folders[index - 1]),
            ),
    );
  }
}

class _FolderRow extends ConsumerWidget {
  const _FolderRow({required this.folder});

  final _Folder folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final isHidden = ref.watch(
      settingsProvider.select(
        (state) => state.value?.hiddenFolders.contains(folder.name) ?? false,
      ),
    );
    return SwitchListTile(
      title: Text(folder.name, style: text.bodyLarge),
      subtitle: Text(
        [
          if (folder.songs > 0) formatCount(folder.songs, 'song', 'songs'),
          if (folder.videos > 0) formatCount(folder.videos, 'video', 'videos'),
        ].join(', '),
        style: text.bodyMedium,
      ),
      value: isHidden,
      onChanged: (value) => ref
          .read(settingsProvider.notifier)
          .hideFolder(folder.name, isHidden: value),
    );
  }
}
