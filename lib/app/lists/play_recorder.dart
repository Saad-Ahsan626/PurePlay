import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/music/domain/entities/song.dart';
import '../../features/music/presentation/notifiers/player_notifier.dart';
import '../../features/playlists/presentation/notifiers/song_plays_notifier.dart';
import 'saved_media.dart';

/// Counts a song once 30 seconds of it were heard, or half of a shorter one.
/// A song that repeats counts again after each full length.
final playRecorderProvider = NotifierProvider<PlayRecorder, void>(
  PlayRecorder.new,
);

class PlayRecorder extends Notifier<void> {
  static const _tick = Duration(seconds: 1);
  static const _enough = Duration(seconds: 30);

  Timer? _timer;
  Song? _song;
  Duration _heard = Duration.zero;
  Duration _countAt = Duration.zero;

  @override
  void build() {
    ref
      ..listen(
        playerProvider.select((player) => (player.current, player.isPlaying)),
        fireImmediately: true,
        (_, now) => _update(now.$1, isPlaying: now.$2),
      )
      ..onDispose(() => _timer?.cancel());
  }

  void _update(Song? song, {required bool isPlaying}) {
    if (song?.id != _song?.id) {
      _heard = Duration.zero;
      final half = (song?.duration ?? Duration.zero) ~/ 2;
      _countAt = half > Duration.zero && half < _enough ? half : _enough;
    }
    _song = song;
    if (song == null || !isPlaying) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(_tick, (_) => _listen());
    }
  }

  void _listen() {
    final song = _song;
    _heard += _tick;
    if (song == null || _heard < _countAt) return;
    _countAt += song.duration > _enough ? song.duration : _enough;
    // The lists are for songs only.
    if (song.isVideo) return;
    ref.read(songPlaysProvider.notifier).record(song.saved);
  }
}
