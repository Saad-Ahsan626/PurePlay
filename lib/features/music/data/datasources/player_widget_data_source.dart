import 'dart:async';

import 'package:pureplay_phone/pureplay_phone.dart';

import 'music_player_data_source.dart';

/// Keeps the home screen widget the same as the player.
class PlayerWidgetDataSource {
  PlayerWidgetDataSource([this._phone = const PureplayPhone()]);

  final PureplayPhone _phone;
  StreamSubscription<void>? _changes;
  (int, bool)? _shown;

  void follow(MusicPlayerDataSource player, {required bool songsHaveArt}) {
    void show() {
      final song = player.currentSong;
      if (song == null) return;
      final isPlaying = player.playback.isPlaying;
      if (_shown == (song.id, isPlaying)) return;
      _shown = (song.id, isPlaying);
      unawaited(
        _phone
            .updateWidget(
              title: song.title,
              artist: song.artist.match(() => song.folder, (name) => name),
              artUri: artUriOf(song, songsHaveArt: songsHaveArt) ?? '',
              isPlaying: isPlaying,
            )
            .catchError((Object _) {}),
      );
    }

    show();
    _changes = player.changes.listen((_) => show());
  }

  void dispose() => _changes?.cancel();
}
