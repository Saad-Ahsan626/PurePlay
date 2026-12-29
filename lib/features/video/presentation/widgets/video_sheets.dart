import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/choice_sheet.dart';
import '../notifiers/video_player_notifier.dart';
import '../track_names.dart';

const _speeds = <double>[0.5, 0.75, 1, 1.25, 1.5, 1.75, 2];

String speedName(double speed) =>
    '${speed == speed.roundToDouble() ? speed.toInt() : speed}x';

Future<void> showSpeeds(BuildContext context) =>
    showChoiceSheet(context, (_) => const _Speeds());

Future<void> showTracks(BuildContext context) =>
    showChoiceSheet(context, (_) => const _Tracks());

class _Speeds extends ConsumerWidget {
  const _Speeds();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      videoPlayerProvider.select((player) => player.speed),
    );
    return ChoiceSheet(
      children: [
        const ChoiceHeading('Speed'),
        for (final speed in _speeds)
          ChoiceRow(
            label: speed == 1 ? '1x, normal' : speedName(speed),
            isSelected: speed == selected,
            onTap: () => ref.read(videoPlayerProvider.notifier).setSpeed(speed),
          ),
      ],
    );
  }
}

class _Tracks extends ConsumerWidget {
  const _Tracks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(videoPlayerProvider);
    final notifier = ref.read(videoPlayerProvider.notifier);
    return ChoiceSheet(
      children: [
        const ChoiceHeading('Subtitles'),
        ChoiceRow(
          label: 'Off',
          isSelected: player.subtitleId == null,
          onTap: () => notifier.selectSubtitle(null),
        ),
        for (final (index, track) in player.subtitles.indexed)
          ChoiceRow(
            label: trackName(track, number: index + 1),
            isSelected: track.id == player.subtitleId,
            onTap: () => notifier.selectSubtitle(track.id),
          ),
        ChoiceRow(
          label: 'Choose a subtitle file',
          icon: Icons.add,
          isSelected: false,
          onTap: notifier.addSubtitle,
        ),
        if (player.audioTracks.length > 1) ...[
          const ChoiceHeading('Audio'),
          for (final (index, track) in player.audioTracks.indexed)
            ChoiceRow(
              label: trackName(track, number: index + 1),
              isSelected: track.id == player.audioId,
              onTap: () => notifier.selectAudio(track.id),
            ),
        ],
      ],
    );
  }
}
