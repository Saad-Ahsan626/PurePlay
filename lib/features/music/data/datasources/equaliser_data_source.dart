import 'dart:async';
import 'dart:io';

import 'package:pureplay_phone/pureplay_phone.dart';

import '../../../../core/storage/json_file.dart';
import '../../domain/entities/equaliser.dart';
import 'music_player_data_source.dart';

/// Keeps the equaliser settings and puts them on the music player's sound.
class EqualiserDataSource {
  EqualiserDataSource(
    Future<Directory> Function() folder, [
    this._phone = const PureplayPhone(),
  ]) : _file = JsonFile(folder, 'equaliser.json');

  static const _saveAfter = Duration(milliseconds: 500);

  final PureplayPhone _phone;
  final JsonFile _file;
  StreamSubscription<int?>? _sessions;
  Timer? _saving;
  int? _sessionId;
  ({bool isOn, List<double> gains})? _now;

  Future<Equaliser> read() async {
    final info = await _phone.getEqualiser();
    final saved = await _saved();
    return Equaliser(
      isOn: saved.isOn,
      minGain: info.minGain,
      maxGain: info.maxGain,
      bands: [
        for (final (index, frequency) in info.frequencies.indexed)
          EqualiserBand(
            frequency: frequency,
            gain: saved.gains.elementAtOrNull(index) ?? 0,
          ),
      ],
    );
  }

  Future<void> set(Equaliser equaliser) {
    _now = (
      isOn: equaliser.isOn,
      gains: [for (final band in equaliser.bands) band.gain],
    );
    // A slider changes many times a second.
    _saving?.cancel();
    _saving = Timer(_saveAfter, _save);
    return _apply();
  }

  void follow(MusicPlayerDataSource player) {
    _sessions = player.audioSessions.listen((id) {
      _sessionId = id;
      // Music matters more than how it is shaped.
      unawaited(_apply().catchError((Object _) {}));
    });
  }

  void dispose() {
    _sessions?.cancel();
    if (_saving?.isActive ?? false) {
      _saving?.cancel();
      _save();
    }
  }

  Future<void> _apply() async {
    final settings = await _saved();
    if (!settings.isOn) return _phone.removeEqualiser();
    final id = _sessionId;
    if (id != null) await _phone.setEqualiser(id, settings.gains);
  }

  Future<({bool isOn, List<double> gains})> _saved() async {
    if (_now case final now?) return now;
    var saved = (isOn: false, gains: const <double>[]);
    try {
      final row = await _file.read() as Map<String, Object?>?;
      if (row != null) {
        saved = (
          isOn: row['isOn']! as bool,
          gains: [
            for (final gain in row['gains']! as List<Object?>)
              (gain! as num).toDouble(),
          ],
        );
      }
    } on Object {
      // A damaged file only means setting it again.
    }
    return _now ??= saved;
  }

  void _save() {
    final now = _now;
    if (now == null) return;
    unawaited(
      _file.write({'isOn': now.isOn, 'gains': now.gains}).catchError((
        Object _,
      ) {
        // For example a full phone. The next change tries again.
      }),
    );
  }
}
