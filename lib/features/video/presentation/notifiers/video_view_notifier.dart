import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum VideoHintKind { message, brightness, volume, back, forward }

/// Something shown over the picture for a moment.
class VideoHint {
  const VideoHint(this.kind, {this.text = '', this.level});

  final VideoHintKind kind;
  final String text;

  /// From 0 to 1, for brightness and volume.
  final double? level;
}

/// How the player looks, apart from what it is playing.
class VideoViewState {
  const VideoViewState({
    this.showsControls = true,
    this.isFilled = false,
    this.isWide,
    this.hint,
  });

  final bool showsControls;

  /// Fills the screen and cuts the edges, instead of fitting the whole picture.
  final bool isFilled;

  /// Which way the screen is turned. Null until the video's shape is known.
  final bool? isWide;
  final VideoHint? hint;

  VideoViewState copyWith({
    bool? showsControls,
    bool? isFilled,
    bool? isWide,
    VideoHint? Function()? hint,
  }) => VideoViewState(
    showsControls: showsControls ?? this.showsControls,
    isFilled: isFilled ?? this.isFilled,
    isWide: isWide ?? this.isWide,
    hint: hint == null ? this.hint : hint(),
  );
}

final videoViewProvider =
    NotifierProvider.autoDispose<VideoViewNotifier, VideoViewState>(
      VideoViewNotifier.new,
    );

class VideoViewNotifier extends Notifier<VideoViewState> {
  static const _controlsStay = Duration(seconds: 3);
  static const _hintStays = Duration(seconds: 1);
  static const _messageStays = Duration(seconds: 4);

  Timer? _controlsTimer;
  Timer? _hintTimer;
  bool _isPlaying = false;

  @override
  VideoViewState build() {
    ref
      ..onDispose(() => _controlsTimer?.cancel())
      ..onDispose(() => _hintTimer?.cancel());
    return const VideoViewState();
  }

  void toggleControls() {
    state = state.copyWith(showsControls: !state.showsControls);
    hideControlsSoon();
  }

  /// Controls stay while a finger is on them.
  void keepControls() => _controlsTimer?.cancel();

  /// They also stay while the video is paused.
  void hideControlsSoon() {
    _controlsTimer?.cancel();
    if (!state.showsControls || !_isPlaying) return;
    _controlsTimer = Timer(
      _controlsStay,
      () => state = state.copyWith(showsControls: false),
    );
  }

  void playingChanged({required bool isPlaying}) {
    _isPlaying = isPlaying;
    if (!isPlaying) state = state.copyWith(showsControls: true);
    hideControlsSoon();
  }

  void toggleFill() => state = state.copyWith(isFilled: !state.isFilled);

  /// Turns the screen to suit the video, unless the user already turned it.
  void suit({required bool isWide}) {
    if (state.isWide == null) state = state.copyWith(isWide: isWide);
  }

  void turn({required bool isWide}) => state = state.copyWith(isWide: isWide);

  void say(String message) =>
      show(VideoHint(VideoHintKind.message, text: message));

  void show(VideoHint hint) {
    _hintTimer?.cancel();
    _hintTimer = Timer(
      hint.kind == VideoHintKind.message ? _messageStays : _hintStays,
      () => state = state.copyWith(hint: () => null),
    );
    state = state.copyWith(hint: () => hint);
  }
}
