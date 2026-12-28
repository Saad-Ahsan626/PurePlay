import 'dart:async';
import 'dart:io';

import '../../../../core/storage/json_file.dart';
import '../../domain/entities/playback.dart';
import '../../domain/entities/song.dart';
import '../models/saved_playback.dart';
import '../models/song_model.dart';
import 'music_player_data_source.dart';

/// Keeps the last queue and position in the app's private folder.
///
/// The queue can be long and rarely changes, so it has its own file.
class SavedPlaybackDataSource {
  SavedPlaybackDataSource(Future<Directory> Function() folder)
    : _queue = JsonFile(folder, 'queue.json'),
      _state = JsonFile(folder, 'playback.json');

  static const _whilePlaying = Duration(seconds: 10);
  static const _afterChange = Duration(milliseconds: 500);

  final JsonFile _queue;
  final JsonFile _state;
  Future<void> _lastWrite = Future.value();
  List<int> _savedIds = const [];
  StreamSubscription<void>? _changes;
  Timer? _regular;
  Timer? _soon;

  /// Null when nothing was saved or the files can't be read.
  Future<SavedPlayback?> read() async {
    try {
      final songs = await _queue.read() as List<Object?>?;
      final now = await _state.read() as Map?;
      if (songs == null || now == null) return null;
      return SavedPlayback(
        songs: [
          for (final song in songs)
            SongModel.fromMap(song! as Map<Object?, Object?>).toEntity(),
        ],
        songId: now['songId'] as int,
        position: Duration(milliseconds: now['positionMs'] as int),
        isShuffled: now['isShuffled'] as bool,
        repeat: RepeatSetting.values.byName(now['repeat'] as String),
      );
    } on Object {
      return null; // A damaged file only means starting with nothing.
    }
  }

  Future<void> save(SavedPlayback now) {
    // One after another, so an older save never lands last.
    return _lastWrite = _lastWrite.then((_) => _write(now)).catchError((
      Object _,
    ) {
      // For example a full phone. The next save tries again.
    });
  }

  /// Saves shortly after each change, and regularly while playing.
  void follow(MusicPlayerDataSource player) {
    void saveNow() {
      final song = player.currentSong;
      if (song == null) return;
      final playback = player.playback;
      unawaited(
        save(
          SavedPlayback(
            songs: player.songs,
            songId: song.id,
            position: player.position,
            isShuffled: playback.isShuffled,
            repeat: playback.repeat,
          ),
        ),
      );
    }

    _changes = player.changes.listen((_) {
      if (!(_soon?.isActive ?? false)) _soon = Timer(_afterChange, saveNow);
      if (!player.playback.isPlaying) {
        _regular?.cancel();
        _regular = null;
      } else {
        _regular ??= Timer.periodic(_whilePlaying, (_) => saveNow());
      }
    });
  }

  void dispose() {
    _changes?.cancel();
    _regular?.cancel();
    _soon?.cancel();
  }

  Future<void> _write(SavedPlayback now) async {
    final ids = [for (final song in now.songs) song.id];
    if (!_sameIds(ids)) {
      await _queue.write([
        for (final Song song in now.songs) SongModel.fromEntity(song).toMap(),
      ]);
      _savedIds = ids;
    }
    await _state.write({
      'songId': now.songId,
      'positionMs': now.position.inMilliseconds,
      'isShuffled': now.isShuffled,
      'repeat': now.repeat.name,
    });
  }

  bool _sameIds(List<int> ids) {
    if (ids.length != _savedIds.length) return false;
    for (var i = 0; i < ids.length; i++) {
      if (ids[i] != _savedIds[i]) return false;
    }
    return true;
  }
}
