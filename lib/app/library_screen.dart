import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/media_access/domain/entities/library_access.dart';
import '../core/media_access/presentation/notifiers/media_access_notifier.dart';
import '../core/media_access/presentation/widgets/access_card.dart';
import '../core/theme/app_spacing.dart';
import '../core/widgets/pureplay_mark.dart';
import '../features/music/presentation/notifiers/songs_notifier.dart';
import '../features/music/presentation/widgets/mini_player.dart';
import '../features/music/presentation/widgets/songs_section.dart';
import '../features/video/presentation/notifiers/videos_notifier.dart';
import '../features/video/presentation/widgets/videos_section.dart';
import 'lists/lists_screen.dart';
import 'settings/settings_screen.dart';

/// Songs and videos on one screen. Only `app` may combine features.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onRestart: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Files and access may have changed while PurePlay was in the background.
  Future<void> _refresh() async {
    await ref.read(mediaAccessProvider.notifier).refresh();
    if (!mounted) return;
    ref
      ..invalidate(songsProvider)
      ..invalidate(videosProvider);
  }

  @override
  Widget build(BuildContext context) {
    final needsAccess = ref.watch(
      mediaAccessProvider.select(
        (state) => state.value?.canReadNothing ?? false,
      ),
    );
    return Scaffold(
      bottomNavigationBar: const MiniPlayer(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Row(
              children: [
                const ExcludeSemantics(child: PurePlayMark(height: 32)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'PurePlay',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Your lists',
                  onPressed: () => ListsScreen.open(context),
                  icon: const Icon(Icons.playlist_play),
                ),
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () => SettingsScreen.open(context),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            if (needsAccess)
              const AccessCard(kinds: {MediaKind.audio, MediaKind.video})
            else ...const [
              SongsSection(),
              SizedBox(height: AppSpacing.xl),
              VideosSection(),
            ],
          ],
        ),
      ),
    );
  }
}
