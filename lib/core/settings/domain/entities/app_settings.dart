class AppSettings {
  const AppSettings({this.hiddenFolders = const {}, this.keepsVideo = true});

  /// Songs and videos in these folders are left out of the library.
  final Set<String> hiddenFolders;

  /// Whether a playing video goes on in a small window when the app is left.
  final bool keepsVideo;

  AppSettings copyWith({Set<String>? hiddenFolders, bool? keepsVideo}) =>
      AppSettings(
        hiddenFolders: hiddenFolders ?? this.hiddenFolders,
        keepsVideo: keepsVideo ?? this.keepsVideo,
      );
}
