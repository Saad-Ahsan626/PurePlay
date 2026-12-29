import 'dart:io';

import '../../../../core/files/text_file.dart';
import '../../../../core/storage/json_file.dart';

/// Lyrics files that were picked for one song, or lie in the lyrics folder.
class LyricsDataSource {
  const LyricsDataSource(this._folder);

  final Future<Directory> Function() _folder;

  /// A picked file comes first. Null when there is none.
  Future<String?> read(int songId, String title) async =>
      await _picked(songId) ??
      await filesChannel.invokeMethod<String>('findLyrics', {
        'songId': songId,
        'title': title,
      });

  Future<void> save(int songId, String text) =>
      _file(songId).write({'text': text});

  Future<String?> folderName() =>
      filesChannel.invokeMethod<String>('getLyricsFolder');

  /// Null when nothing was picked.
  Future<String?> pickFolder() =>
      filesChannel.invokeMethod<String>('pickLyricsFolder');

  Future<String?> _picked(int songId) async {
    try {
      final saved = await _file(songId).read() as Map<String, Object?>?;
      return saved?['text'] as String?;
    } on Object {
      return null; // A damaged copy only means picking the file again.
    }
  }

  JsonFile _file(int songId) => JsonFile(_folder, 'lyrics_$songId.json');
}
