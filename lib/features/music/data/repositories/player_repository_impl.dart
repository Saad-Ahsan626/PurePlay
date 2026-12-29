import 'package:fpdart/fpdart.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/playback.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/player_repository.dart';
import '../datasources/equaliser_data_source.dart';
import '../datasources/media_session_data_source.dart';
import '../datasources/music_player_data_source.dart';
import '../datasources/saved_playback_data_source.dart';

class PlayerRepositoryImpl implements PlayerRepository {
  const PlayerRepositoryImpl(
    this._source,
    this._session,
    this._saved,
    this._equaliser,
  );

  final MusicPlayerDataSource _source;
  final MediaSessionDataSource _session;
  final SavedPlaybackDataSource _saved;
  final EqualiserDataSource _equaliser;

  @override
  ResultFuture<Unit> start() => _run(() async {
    _equaliser.follow(_source);
    final saved = await _saved.read();
    if (saved != null) await _source.restore(saved);
    _saved.follow(_source);
    await _session.connect(_source);
  });

  @override
  ResultStream<Playback> watchPlayback() =>
      _source.watchPlayback().map(Right.new);

  @override
  ResultStream<PlaybackPosition> watchPosition() =>
      _source.watchPosition().map(Right.new);

  @override
  ResultStream<Song> watchUnplayable() =>
      _source.watchUnplayable().map(Right.new);

  @override
  ResultFuture<Unit> playSongs(List<Song> songs, {required int startIndex}) =>
      _run(() => _source.playSongs(songs, startIndex));

  @override
  ResultFuture<Unit> resume() => _run(_source.resume);

  @override
  ResultFuture<Unit> pause() => _run(_source.pause);

  @override
  ResultFuture<Unit> skipNext() => _run(_source.skipNext);

  @override
  ResultFuture<Unit> skipPrevious() => _run(_source.skipPrevious);

  @override
  ResultFuture<Unit> skipTo(int songId) => _run(() => _source.skipTo(songId));

  @override
  ResultFuture<Unit> addToQueue(Song song, {required bool next}) =>
      _run(() => _source.addToQueue(song, next: next));

  @override
  ResultFuture<Unit> removeFromQueue(int songId) =>
      _run(() => _source.removeFromQueue(songId));

  @override
  ResultFuture<Unit> seekTo(Duration position) =>
      _run(() => _source.seekTo(position));

  @override
  ResultFuture<Unit> setShuffle({required bool enabled}) =>
      _run(() => _source.setShuffle(enabled: enabled));

  @override
  ResultFuture<Unit> setRepeat(RepeatSetting repeat) =>
      _run(() => _source.setRepeat(repeat));

  ResultFuture<Unit> _run(Future<void> Function() action) =>
      guardMedia(() async {
        await action();
        return unit;
      }, message: 'The player could not do that');
}
