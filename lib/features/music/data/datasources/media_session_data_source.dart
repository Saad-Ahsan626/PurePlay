import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/media_channel.dart';
import '../../domain/entities/song.dart';
import 'music_player_data_source.dart';
import 'player_widget_data_source.dart';

/// Connects the player to Android: the notification, the lock screen, and
/// headphone and Bluetooth buttons, and the home screen widget.
class MediaSessionDataSource {
  final _widget = PlayerWidgetDataSource();

  void dispose() => _widget.dispose();

  Future<void> connect(MusicPlayerDataSource player) async {
    final songsHaveArt = await _songsHaveArt();
    _widget.follow(player, songsHaveArt: songsHaveArt);
    await AudioService.init(
      builder: () => _MusicHandler(player, songsHaveArt: songsHaveArt),
      config: const AudioServiceConfig(
        androidNotificationChannelId:
            'io.github.saadahsan626.pureplay.playback',
        androidNotificationChannelName: 'Playback',
        androidNotificationIcon: 'drawable/ic_notification',
        artDownscaleWidth: 512,
        artDownscaleHeight: 512,
      ),
    );
  }

  /// Android 10 and newer read artwork from the song, older ones from its album.
  Future<bool> _songsHaveArt() async {
    try {
      final version = await mediaChannel.invokeMethod<int>('getSdkVersion');
      return (version ?? 29) >= 29;
    } on MissingPluginException {
      return true; // Started by a headphone button, without a screen.
    }
  }
}

class _MusicHandler extends BaseAudioHandler {
  _MusicHandler(this._player, {required this.songsHaveArt}) {
    // Both live as long as the app, so there is nothing to cancel.
    _player.changes.listen((_) => _publish());
    _publish();
  }

  final MusicPlayerDataSource _player;
  final bool songsHaveArt;
  bool _isClosed = false;

  @override
  Future<void> play() => _player.resume();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> skipToNext() => _player.skipNext();

  @override
  Future<void> skipToPrevious() => _player.skipPrevious();

  @override
  Future<void> seek(Duration position) => _player.seekTo(position);

  @override
  Future<void> stop() async {
    _isClosed = true;
    await _player.stop();
    _publish();
    await super.stop();
  }

  /// The app was swiped away. Music goes on; a paused player closes.
  @override
  Future<void> onTaskRemoved() async {
    if (!_player.playback.isPlaying) await stop();
  }

  void _publish() {
    final song = _player.currentSong;
    final isPlaying = _player.playback.isPlaying;
    if (isPlaying) _isClosed = false;
    if (song != null && song.id.toString() != mediaItem.value?.id) {
      mediaItem.add(_describe(song));
    }
    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.skipToPrevious,
          if (isPlaying) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {MediaAction.seek},
        androidCompactActionIndices: const [0, 1, 2],
        processingState: song == null || _isClosed
            ? AudioProcessingState.idle
            : AudioProcessingState.ready,
        // A pause lets the phone's processor sleep. Android 12 and newer then
        // won't let music restart by itself, so a call doesn't count as one.
        playing: isPlaying || _player.isInterrupted,
        speed: _player.isInterrupted ? 0 : 1,
        updatePosition: _player.position,
      ),
    );
  }

  MediaItem _describe(Song song) {
    final art = artUriOf(song, songsHaveArt: songsHaveArt);
    return MediaItem(
      id: song.id.toString(),
      title: song.title,
      artist: song.artist.match(() => song.folder, (name) => name),
      album: song.album.toNullable(),
      duration: song.duration > Duration.zero ? song.duration : null,
      artUri: art == null ? null : Uri.parse(art),
      extras: {if (songsHaveArt) 'loadThumbnailUri': songUri(song)},
    );
  }
}
