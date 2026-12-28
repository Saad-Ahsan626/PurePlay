import 'dart:convert';
import 'dart:io';

/// A small file in the app's private folder.
class JsonFile {
  const JsonFile(this._folder, this._name);

  final Future<Directory> Function() _folder;
  final String _name;

  /// Null when there is no file yet.
  Future<Object?> read() async {
    final file = File('${(await _folder()).path}/$_name');
    return await file.exists() ? jsonDecode(await file.readAsString()) : null;
  }

  /// Writes beside the old file first, so a crash can't leave half a file.
  Future<void> write(Object content) async {
    final path = '${(await _folder()).path}/$_name';
    final next = File('$path.new');
    await next.writeAsString(jsonEncode(content), flush: true);
    await next.rename(path);
  }
}
