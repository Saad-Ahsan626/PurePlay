import '../../domain/entities/video.dart';

class VideoModel {
  const VideoModel({
    required this.id,
    required this.name,
    required this.folder,
    required this.durationMs,
    required this.sizeBytes,
    required this.addedAtSeconds,
  });

  factory VideoModel.fromMap(Map<Object?, Object?> map) => VideoModel(
    id: map['id']! as int,
    name: map['name'] as String? ?? '',
    folder: map['folder'] as String? ?? '',
    durationMs: map['durationMs'] as int? ?? 0,
    sizeBytes: map['sizeBytes'] as int? ?? 0,
    addedAtSeconds: map['addedAtSeconds'] as int? ?? 0,
  );

  final int id;
  final String name;
  final String folder;
  final int durationMs;
  final int sizeBytes;
  final int addedAtSeconds;

  Video toEntity() => Video(
    id: id,
    name: name,
    folder: folder,
    duration: Duration(milliseconds: durationMs),
    sizeBytes: sizeBytes,
    addedAt: DateTime.fromMillisecondsSinceEpoch(addedAtSeconds * 1000),
  );
}
