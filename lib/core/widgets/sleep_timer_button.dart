import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../playback/sleep_timer.dart';
import '../utils/formatters.dart';
import 'choice_sheet.dart';

/// Opens the sleep timer. The moon is filled while it runs.
class SleepTimerButton extends ConsumerWidget {
  const SleepTimerButton({super.key, this.forSongs = false});

  /// Songs can also be stopped at their end. A video ends by itself.
  final bool forSongs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOn = ref.watch(sleepTimerProvider.select((timer) => timer != null));
    return IconButton(
      tooltip: isOn ? 'Sleep timer is on' : 'Sleep timer',
      onPressed: () => showSleepTimer(context, forSongs: forSongs),
      icon: Icon(isOn ? Icons.bedtime : Icons.bedtime_outlined),
    );
  }
}

Future<void> showSleepTimer(BuildContext context, {required bool forSongs}) =>
    showChoiceSheet(context, (_) => _SleepTimerSheet(forSongs: forSongs));

/// For example "Stops in 14:59".
String sleepTimerText(SleepTimer timer) => switch (timer.left) {
  null => 'Stops at the end of this song',
  final left => 'Stops in ${formatDuration(left)}',
};

class _SleepTimerSheet extends ConsumerWidget {
  const _SleepTimerSheet({required this.forSongs});

  static const _minutes = [15, 30, 45, 60, 90];

  final bool forSongs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(sleepTimerProvider);
    final notifier = ref.read(sleepTimerProvider.notifier);
    return ChoiceSheet(
      children: [
        const ChoiceHeading('Sleep timer'),
        if (timer != null) ...[
          ChoiceRow(
            label: sleepTimerText(timer),
            isSelected: true,
            onTap: () {},
          ),
          ChoiceRow(
            label: 'Turn off',
            icon: Icons.close,
            isSelected: false,
            onTap: notifier.cancel,
          ),
        ],
        for (final minutes in _minutes)
          ChoiceRow(
            label: '$minutes minutes',
            isSelected: false,
            onTap: () => notifier.start(Duration(minutes: minutes)),
          ),
        if (forSongs && !(timer?.isAtSongEnd ?? false))
          ChoiceRow(
            label: 'At the end of this song',
            isSelected: false,
            onTap: notifier.startAtSongEnd,
          ),
      ],
    );
  }
}
