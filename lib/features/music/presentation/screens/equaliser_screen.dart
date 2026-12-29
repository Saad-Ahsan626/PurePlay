import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/choice_menu.dart';
import '../../../../core/widgets/message_card.dart';
import '../../domain/entities/equaliser.dart';
import '../notifiers/equaliser_notifier.dart';
import '../widgets/mini_player.dart';

class EqualiserScreen extends ConsumerWidget {
  const EqualiserScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const EqualiserScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      bottomNavigationBar: const MiniPlayer(),
      appBar: AppBar(title: const Text('Equaliser')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        children: ref
            .watch(equaliserProvider)
            .when(
              loading: () => const [],
              error: (error, _) => [
                MessageCard(
                  message: error is Failure
                      ? error.message
                      : 'Something went wrong',
                ),
              ],
              data: (equaliser) => _controls(
                context,
                equaliser,
                ref.read(equaliserProvider.notifier),
              ),
            ),
      ),
    );
  }

  List<Widget> _controls(
    BuildContext context,
    Equaliser equaliser,
    EqualiserNotifier notifier,
  ) {
    final text = Theme.of(context).textTheme;
    return [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Use equaliser', style: text.bodyLarge),
        subtitle: Text(
          'For music. Videos keep their own sound',
          style: text.bodyMedium,
        ),
        value: equaliser.isOn,
        onChanged: (on) => notifier.turn(on: on),
      ),
      if (equaliser.isOn) ...[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ChoiceMenu<EqualiserPreset?>(
            name: 'Preset',
            selected: equaliser.preset,
            choices: EqualiserPreset.values,
            labelOf: (preset) => preset?.label ?? 'Your own',
            onSelected: (preset) => notifier.usePreset(preset!),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final (index, band) in equaliser.bands.indexed)
          _Band(
            band: band,
            min: equaliser.minGain,
            max: equaliser.maxGain,
            onChanged: (gain) => notifier.setGain(index, gain),
          ),
      ],
    ];
  }
}

class _Band extends StatelessWidget {
  const _Band({
    required this.band,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final EqualiserBand band;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final name = frequencyName(band.frequency);
    final gain = gainName(band.gain);
    final style = Theme.of(context).textTheme.bodyMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: style),
              Text(gain, style: style),
            ],
          ),
        ),
        MergeSemantics(
          child: Semantics(
            label: name,
            child: Slider(
              value: band.gain.clamp(min, max),
              min: min,
              max: max,
              semanticFormatterCallback: gainName,
              // Settles on 0, which is hard to hit by hand.
              onChanged: (value) => onChanged(value.abs() < 0.4 ? 0 : value),
            ),
          ),
        ),
      ],
    );
  }
}

/// For example "910 Hz" or "3.6 kHz".
String frequencyName(double hertz) {
  if (hertz < 1000) return '${hertz.round()} Hz';
  final kilo = (hertz / 1000).toStringAsFixed(1);
  return '${kilo.endsWith('.0') ? kilo.substring(0, kilo.length - 2) : kilo} '
      'kHz';
}

String gainName(double decibels) {
  final rounded = decibels.round();
  return '${rounded > 0 ? '+' : ''}$rounded dB';
}
