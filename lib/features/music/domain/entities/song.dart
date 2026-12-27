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
  });

  final int id;
  final String title;
  final Option<String> artist;
  final Option<String> album;
  final int albumId;
  final String folder;
  final Duration duration;
  final DateTime addedAt;
}
