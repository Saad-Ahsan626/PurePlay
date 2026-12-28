import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../notifiers/video_player_notifier.dart';
import '../track_names.dart';

const _speeds = <double>[0.5, 0.75, 1, 1.25, 1.5, 1.75, 2];

String speedName(double speed) =>
    '${speed == speed.roundToDouble() ? speed.toInt() : speed}x';

Future<void> showSpeeds(BuildContext context) =>
    _show(context, const _Speeds());

Future<void> showTracks(BuildContext context) =>
    _show(context, const _Tracks());

Future<void> _show(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.raised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
      builder: (_) => child,
    );

class _Speeds extends ConsumerWidget {
  const _Speeds();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      videoPlayerProvider.select((player) => player.speed),
    );
    return _Sheet(
      children: [
        const _Heading('Speed'),
        for (final speed in _speeds)
          _Choice(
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
    return _Sheet(
      children: [
        const _Heading('Subtitles'),
        _Choice(
          label: 'Off',
          isSelected: player.subtitleId == null,
          onTap: () => notifier.selectSubtitle(null),
        ),
        for (final (index, track) in player.subtitles.indexed)
          _Choice(
            label: trackName(track, number: index + 1),
            isSelected: track.id == player.subtitleId,
            onTap: () => notifier.selectSubtitle(track.id),
          ),
        _Choice(
          label: 'Choose a subtitle file',
          icon: Icons.add,
          isSelected: false,
          onTap: notifier.addSubtitle,
        ),
        if (player.audioTracks.length > 1) ...[
          const _Heading('Audio'),
          for (final (index, track) in player.audioTracks.indexed)
            _Choice(
              label: trackName(track, number: index + 1),
              isSelected: track.id == player.audioId,
              onTap: () => notifier.selectAudio(track.id),
            ),
        ],
      ],
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    shrinkWrap: true,
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    children: children,
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.md,
      AppSpacing.lg,
      AppSpacing.xs,
    ),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    child: ListTile(
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
      leading: SizedBox(
        width: 24,
        child: isSelected ? const Icon(Icons.check) : Icon(icon),
      ),
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
    ),
  );
}
