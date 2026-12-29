import 'package:fpdart/fpdart.dart';

import '../../domain/entities/song.dart';

class SongModel {
  const SongModel({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumId,
    required this.folder,
    required this.durationMs,
    required this.addedAtSeconds,
    this.isVideo = false,
  });

  factory SongModel.fromMap(Map<Object?, Object?> map) => SongModel(
    id: map['id']! as int,
    title: map['title'] as String? ?? '',
    artist: map['artist'] as String?,
    album: map['album'] as String?,
    albumId: map['albumId'] as int? ?? 0,
    folder: map['folder'] as String? ?? '',
    durationMs: map['durationMs'] as int? ?? 0,
    addedAtSeconds: map['addedAtSeconds'] as int? ?? 0,
    isVideo: map['isVideo'] as bool? ?? false,
  );

  factory SongModel.fromEntity(Song song) => SongModel(
    id: song.id,
    title: song.title,
    artist: song.artist.toNullable(),
    album: song.album.toNullable(),
    albumId: song.albumId,
    folder: song.folder,
    durationMs: song.duration.inMilliseconds,
    addedAtSeconds: song.addedAt.millisecondsSinceEpoch ~/ 1000,
    isVideo: song.isVideo,
  );

  final int id;
  final String title;
  final String? artist;
  final String? album;
  final int albumId;
  final String folder;
  final int durationMs;
  final int addedAtSeconds;
  final bool isVideo;

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'artist': artist,
    'album': album,
    'albumId': albumId,
    'folder': folder,
    'durationMs': durationMs,
    'addedAtSeconds': addedAtSeconds,
    'isVideo': isVideo,
  };

  Song toEntity() => Song(
    id: id,
    title: title,
    artist: Option.fromNullable(artist),
    album: Option.fromNullable(album),
    albumId: albumId,
    folder: folder,
    duration: Duration(milliseconds: durationMs),
    addedAt: DateTime.fromMillisecondsSinceEpoch(addedAtSeconds * 1000),
    isVideo: isVideo,
  );
}
