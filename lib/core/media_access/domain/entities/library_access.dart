enum MediaKind { audio, video }

enum MediaAccess {
  granted,

  /// Android 14 and newer: only the videos the user picked.
  limited,
  denied,

  /// Android no longer shows the question, so only its settings can help.
  blocked;

  bool get canRead => this == granted || this == limited;
}

class LibraryAccess {
  const LibraryAccess({required this.audio, required this.video});

  final MediaAccess audio;
  final MediaAccess video;

  MediaAccess of(MediaKind kind) => switch (kind) {
    MediaKind.audio => audio,
    MediaKind.video => video,
  };

  bool get canReadNothing => !audio.canRead && !video.canRead;

  @override
  bool operator ==(Object other) =>
      other is LibraryAccess && other.audio == audio && other.video == video;

  @override
  int get hashCode => Object.hash(audio, video);
}
