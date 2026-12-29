import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/message_card.dart';
import '../../domain/entities/lyrics.dart';
import '../../domain/entities/song.dart';
import '../../domain/usecases/get_lyrics.dart';
import '../notifiers/lyrics_notifier.dart';
import '../notifiers/player_notifier.dart';
import '../widgets/mini_player.dart';

/// The words of the song that is playing. Timed lines follow the music.
class LyricsScreen extends ConsumerWidget {
  const LyricsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playerProvider.select((player) => player.current));
    if (song == null) return const Scaffold();
    final params = GetLyricsParams(songId: song.id, title: song.title);
    return Scaffold(
      bottomNavigationBar: const MiniPlayer(),
      appBar: AppBar(
        title: Text(song.title),
        actions: [
          IconButton(
            tooltip: 'Choose a lyrics file',
            onPressed: () =>
                ref.read(lyricsFileProvider.notifier).pick(song.id),
            icon: const Icon(Icons.file_open_outlined),
          ),
        ],
      ),
      body: ref
          .watch(lyricsProvider(params))
          .when(
            loading: () => const SizedBox.shrink(),
            error: (error, _) => _Message(
              text: error is Failure ? error.message : 'Something went wrong',
            ),
            data: (lyrics) => lyrics.match(
              () => _NoLyrics(song: song),
              (lyrics) => _Lines(key: ValueKey(song.id), lyrics: lyrics),
            ),
          ),
    );
  }
}

class _NoLyrics extends ConsumerWidget {
  const _NoLyrics({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folder = ref.watch(
      lyricsFolderProvider.select((state) => state.value?.toNullable()),
    );
    return _Message(
      text: folder == null
          ? 'No lyrics for this song yet. Choose the folder with your LRC '
                'files, and PurePlay finds the ones named like your songs'
          : 'No lyrics for this song in $folder',
      label: folder == null ? 'Choose folder' : 'Choose another folder',
      onAction: ref.read(lyricsFolderProvider.notifier).pick,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.label, this.onAction});

  final String text;
  final String? label;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.lg),
    children: [
      MessageCard(message: text, actionLabel: label, onAction: onAction),
    ],
  );
}

class _Lines extends ConsumerStatefulWidget {
  const _Lines({super.key, required this.lyrics});

  final Lyrics lyrics;

  @override
  ConsumerState<_Lines> createState() => _LinesState();
}

class _LinesState extends ConsumerState<_Lines> {
  static const _scroll = Duration(milliseconds: 300);

  late final _keys = [for (final _ in widget.lyrics.lines) GlobalKey()];

  void _show(int index) {
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final line = _keys[index].currentContext;
      if (!mounted || line == null) return;
      Scrollable.ensureVisible(
        line,
        alignment: 0.4,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : _scroll,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final lyrics = widget.lyrics;
    final now = playbackPositionProvider.select(
      (state) => lyrics.indexAt(state.value?.position ?? Duration.zero),
    );
    ref.listen(now, (_, index) => _show(index));
    final current = ref.watch(now);
    final style = Theme.of(
      context,
    ).textTheme.titleLarge?.copyWith(fontSize: 20, height: 1.4);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, line) in lyrics.lines.indexed)
            InkWell(
              key: _keys[index],
              onTap: lyrics.isTimed
                  ? () => ref.read(playerProvider.notifier).seekTo(line.time)
                  : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  line.text,
                  style: !lyrics.isTimed || index == current
                      ? style
                      : style?.copyWith(color: AppColors.softGrey),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
