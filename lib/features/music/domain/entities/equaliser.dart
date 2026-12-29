import 'dart:math';

class EqualiserBand {
  const EqualiserBand({required this.frequency, required this.gain});

  /// The middle of the band, in hertz.
  final double frequency;

  /// In decibels. 0 changes nothing.
  final double gain;
}

class Equaliser {
  const Equaliser({
    required this.isOn,
    required this.bands,
    required this.minGain,
    required this.maxGain,
  });

  final bool isOn;

  /// Lowest sounds first. The phone decides how many there are.
  final List<EqualiserBand> bands;
  final double minGain;
  final double maxGain;

  /// Null when the bands were set by hand.
  EqualiserPreset? get preset => EqualiserPreset.values
      .where(
        (preset) => withPreset(preset).bands.indexed.every(
          (row) => (row.$2.gain - bands[row.$1].gain).abs() < 0.05,
        ),
      )
      .firstOrNull;

  Equaliser turned({required bool on}) => _copy(isOn: on);

  Equaliser withGain(int index, double gain) => _copy(
    bands: [
      for (final (i, band) in bands.indexed)
        i == index
            ? EqualiserBand(frequency: band.frequency, gain: gain)
            : band,
    ],
  );

  Equaliser withPreset(EqualiserPreset preset) => _copy(
    bands: [
      for (final band in bands)
        EqualiserBand(
          frequency: band.frequency,
          gain: preset.gainAt(band.frequency).clamp(minGain, maxGain),
        ),
    ],
  );

  Equaliser _copy({bool? isOn, List<EqualiserBand>? bands}) => Equaliser(
    isOn: isOn ?? this.isOn,
    bands: bands ?? this.bands,
    minGain: minGain,
    maxGain: maxGain,
  );
}

/// Ready-made shapes, given in decibels at [_points].
enum EqualiserPreset {
  flat('Flat', [0, 0, 0, 0, 0]),
  bass('More bass', [6, 4, 0, 0, 0]),
  treble('More treble', [0, 0, 0, 3, 6]),
  bassAndTreble('Bass and treble', [5, 2, -1, 2, 5]),
  voice('Clear voice', [-3, 0, 4, 4, 0]);

  const EqualiserPreset(this.label, this._gains);

  static const _points = <double>[60, 230, 910, 3600, 14000];

  final String label;
  final List<double> _gains;

  /// Phones have different bands, so the shape is read between its points.
  double gainAt(double frequency) {
    if (frequency <= _points.first) return _gains.first;
    for (var i = 1; i < _points.length; i++) {
      if (frequency > _points[i]) continue;
      final way =
          log(frequency / _points[i - 1]) / log(_points[i] / _points[i - 1]);
      return _gains[i - 1] + (_gains[i] - _gains[i - 1]) * way;
    }
    return _gains.last;
  }
}
