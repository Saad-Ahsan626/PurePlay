import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../notifiers/player_notifier.dart';
import '../widgets/song_tile.dart';

/// The songs in the order they will play.
class QueueScreen extends ConsumerStatefulWidget {
  const QueueScreen({super.key});

  @override
  ConsumerState<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends ConsumerState<QueueScreen> {
  static const double _rowHeight = 64;

  // Opens near the song that is playing, not at the top of a long queue.
  late final _scroll = ScrollController(
    initialScrollOffset: ref.read(playerProvider).index * _rowHeight,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(playerProvider);
    final notifier = ref.read(playerProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Queue')),
      body: Scrollbar(
        controller: _scroll,
        child: ListView.builder(
          controller: _scroll,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            MediaQuery.paddingOf(context).bottom + AppSpacing.xl,
          ),
          itemCount: player.queue.length,
          itemBuilder: (_, index) {
            final song = player.queue[index];
            return SongTile(
              key: ValueKey(song.id),
              song: song,
              onTap: () => notifier.skipTo(song),
              // The song that is playing stays; the space keeps rows aligned.
              action: index == player.index
                  ? const SizedBox(width: 48)
                  : IconButton(
                      tooltip: 'Remove ${song.title} from queue',
                      onPressed: () => notifier.remove(song),
                      icon: const Icon(Icons.close),
                    ),
            );
          },
        ),
      ),
    );
  }
}
