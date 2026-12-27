class Video {
  const Video({
    required this.id,
    required this.name,
    required this.folder,
    required this.duration,
    required this.sizeBytes,
    required this.addedAt,
  });

  final int id;
  final String name;
  final String folder;
  final Duration duration;
  final int sizeBytes;
  final DateTime addedAt;
}
