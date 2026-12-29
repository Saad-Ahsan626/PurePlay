import 'dart:async';

import 'package:flutter/services.dart';

import '../../domain/repositories/screen_repository.dart';

class ScreenDataSource {
  ScreenDataSource() {
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'play':
          _onPlay?.call();
        case 'pause':
          _onPause?.call();
        case 'smallWindow':
          _smallWindow.add(call.arguments as bool);
      }
    });
  }

  static const _channel = MethodChannel('pureplay/screen');

  // Lives as long as the app.
  final _smallWindow = StreamController<bool>.broadcast();
  void Function()? _onPlay;
  void Function()? _onPause;

  /// Whether the app is shown in a small window over other apps.
  Stream<bool> watchSmallWindow() => _smallWindow.stream;

  /// The shape of that window, and whether it opens when the app is left.
  Future<void> setSmallWindow({
    required int width,
    required int height,
    required bool whenLeaving,
  }) => _channel.invokeMethod<void>('setSmallWindow', {
    'width': width,
    'height': height,
    'whenLeaving': whenLeaving,
  });

  /// False when the phone doesn't allow it.
  Future<bool> openSmallWindow() async =>
      await _channel.invokeMethod<bool>('openSmallWindow') ?? false;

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
    _onPlay = onPlay;
    _onPause = onPause;
    return _channel.invokeMethod<void>('takeButtons', isPlaying);
  }

  Future<void> releaseButtons() {
    _onPlay = _onPause = null;
    return _channel.invokeMethod<void>('releaseButtons');
  }
}
