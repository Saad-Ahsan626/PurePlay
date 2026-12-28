import 'dart:io';

import '../../../../core/storage/json_file.dart';
import '../models/subtitle_file.dart';

/// Keeps a copy of the subtitle file picked for each video, so it only has to
/// be picked once.
class SubtitleDataSource {
  const SubtitleDataSource(this._folder);

  final Future<Directory> Function() _folder;

  Future<SubtitleFile?> read(int videoId) async {
    try {
      final saved = await _file(videoId).read() as Map<String, Object?>?;
      return saved == null
          ? null
          : SubtitleFile(
              name: saved['name']! as String,
              text: saved['text']! as String,
            );
    } on Object {
      return null; // A damaged copy only means picking the file again.
    }
  }

  Future<void> save(int videoId, SubtitleFile subtitle) =>
      _file(videoId).write({'name': subtitle.name, 'text': subtitle.text});

  JsonFile _file(int videoId) => JsonFile(_folder, 'subtitle_$videoId.json');
}
