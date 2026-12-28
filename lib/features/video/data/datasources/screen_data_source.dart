import 'package:flutter/services.dart';

import '../../domain/repositories/screen_repository.dart';
import '../models/subtitle_file.dart';

class ScreenDataSource {
  static const _channel = MethodChannel('pureplay/screen');

  Future<double> getLevel(ScreenLevel level) async =>
      await _channel.invokeMethod<double>(switch (level) {
        ScreenLevel.brightness => 'getBrightness',
        ScreenLevel.volume => 'getVolume',
      }) ??
      0;

  Future<void> setLevel(ScreenLevel level, double value) =>
      _channel.invokeMethod<void>(switch (level) {
        ScreenLevel.brightness => 'setBrightness',
        ScreenLevel.volume => 'setVolume',
      }, value);

  Future<void> resetBrightness() =>
      _channel.invokeMethod<void>('resetBrightness');

  /// Makes headphone buttons control the video, until [releaseButtons].
  Future<void> takeButtons({
    required bool isPlaying,
    required void Function() onPlay,
    required void Function() onPause,
  }) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'play') onPlay();
      if (call.method == 'pause') onPause();
    });
    return _channel.invokeMethod<void>('takeButtons', isPlaying);
  }

  Future<void> releaseButtons() {
    _channel.setMethodCallHandler(null);
    return _channel.invokeMethod<void>('releaseButtons');
  }

  /// Null when nothing was picked.
  Future<SubtitleFile?> pickSubtitle() async {
    final file = await _channel.invokeMapMethod<String, String>('pickSubtitle');
    return file == null
        ? null
        : SubtitleFile(name: file['name'] ?? '', text: file['text'] ?? '');
  }
}
