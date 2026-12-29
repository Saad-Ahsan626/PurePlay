import 'package:flutter/services.dart';

/// Phone features that must also work when music plays without an open screen.
/// A plugin is the only code Android starts with the playback service.
class PureplayPhone {
  const PureplayPhone();

  static const _channel = MethodChannel('pureplay/phone');

  /// Throws a [PlatformException] when the phone has no equaliser.
  Future<EqualiserInfo> getEqualiser() async {
    final info = (await _channel.invokeMapMethod<String, Object?>(
      'getEqualiser',
    ))!;
    return EqualiserInfo(
      minGain: info['minGain']! as double,
      maxGain: info['maxGain']! as double,
      frequencies: (info['frequencies']! as List<Object?>).cast<double>(),
    );
  }

  /// Changes the sound of [sessionId]. Gains are in decibels, one per band.
  Future<void> setEqualiser(int sessionId, List<double> gains) =>
      _channel.invokeMethod<void>('setEqualiser', {
        'sessionId': sessionId,
        'gains': gains,
      });

  Future<void> removeEqualiser() =>
      _channel.invokeMethod<void>('removeEqualiser');

  /// Shows a song on the home screen widget. [artUri] is a file to take the
  /// picture from.
  Future<void> updateWidget({
    required String title,
    required String artist,
    required String artUri,
    required bool isPlaying,
  }) => _channel.invokeMethod<void>('updateWidget', {
    'title': title,
    'artist': artist,
    'artUri': artUri,
    'isPlaying': isPlaying,
  });
}

class EqualiserInfo {
  const EqualiserInfo({
    required this.minGain,
    required this.maxGain,
    required this.frequencies,
  });

  final double minGain;
  final double maxGain;

  /// The middle of each band, in hertz.
  final List<double> frequencies;
}
