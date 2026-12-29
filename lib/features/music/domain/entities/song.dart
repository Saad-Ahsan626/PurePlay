import 'package:fpdart/fpdart.dart';

class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumId,
    required this.folder,
    required this.duration,
    required this.addedAt,
    this.isVideo = false,
  });

  final int id;
  final String title;
  final Option<String> artist;
  final Option<String> album;
  final int albumId;
  final String folder;
  final Duration duration;
  final DateTime addedAt;

  /// A video in the queue. Only its sound is played.
  final bool isVideo;
}
