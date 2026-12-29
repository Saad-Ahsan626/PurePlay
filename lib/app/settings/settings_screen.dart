import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/playback/sleep_timer.dart';
import '../../core/settings/presentation/notifiers/settings_notifier.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pureplay_mark.dart';
import '../../core/widgets/sleep_timer_button.dart';
import '../../features/music/presentation/notifiers/lyrics_notifier.dart';
import '../../features/music/presentation/screens/equaliser_screen.dart';
import '../../features/music/presentation/widgets/mini_player.dart';
import 'hidden_folders_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: const MiniPlayer(),
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        const _SleepTimer(),
        _Setting(
          icon: Icons.tune,
          title: 'Equaliser',
          onTap: () => EqualiserScreen.open(context),
        ),
        const _LyricsFolder(),
        const _SmallWindow(),
        const _HiddenFolders(),
        _Setting(
          icon: Icons.info_outline,
          title: 'About PurePlay',
          detail: 'No ads, no tracking, no internet access',
          onTap: () => showAboutDialog(
            context: context,
            applicationName: 'PurePlay',
            applicationIcon: const PurePlayMark(height: 40),
          ),
        ),
      ],
    ),
  );
}

class _SleepTimer extends ConsumerWidget {
  const _SleepTimer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(sleepTimerProvider);
    return _Setting(
      icon: Icons.bedtime_outlined,
      title: 'Sleep timer',
      detail: timer == null ? 'Off' : sleepTimerText(timer),
      onTap: () => showSleepTimer(context, forSongs: true),
    );
  }
}

class _LyricsFolder extends ConsumerWidget {
  const _LyricsFolder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folder = ref.watch(
      lyricsFolderProvider.select((state) => state.value?.toNullable()),
    );
    return _Setting(
      icon: Icons.lyrics_outlined,
      title: 'Lyrics folder',
      detail: folder ?? 'Where your LRC files are',
      onTap: ref.read(lyricsFolderProvider.notifier).pick,
    );
  }
}

class _SmallWindow extends ConsumerWidget {
  const _SmallWindow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return SwitchListTile(
      secondary: const Icon(Icons.picture_in_picture_alt_outlined),
      title: Text('Keep video in a small window', style: text.bodyLarge),
      subtitle: Text(
        'When you leave PurePlay while a video plays',
        style: text.bodyMedium,
      ),
      value: ref.watch(
        settingsProvider.select((state) => state.value?.keepsVideo ?? true),
      ),
      onChanged: (value) =>
          ref.read(settingsProvider.notifier).keepVideo(keepsVideo: value),
    );
  }
}

class _HiddenFolders extends ConsumerWidget {
  const _HiddenFolders();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(
      settingsProvider.select((s) => s.value?.hiddenFolders.length ?? 0),
    );
    return _Setting(
      icon: Icons.folder_off_outlined,
      title: 'Hidden folders',
      detail: count == 0 ? 'None' : formatCount(count, 'folder', 'folders'),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const HiddenFoldersScreen()),
      ),
    );
  }
}

class _Setting extends StatelessWidget {
  const _Setting({
    required this.icon,
    required this.title,
    required this.onTap,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final detail = this.detail;
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: text.bodyLarge),
      subtitle: detail == null ? null : Text(detail, style: text.bodyMedium),
      onTap: onTap,
    );
  }
}
