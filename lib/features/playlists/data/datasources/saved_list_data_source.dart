import '../../../../core/storage/json_file.dart';
import '../models/saved_list_models.dart';

/// One list in one file.
class SavedListDataSource<T> {
  SavedListDataSource(this._file, {required this.fromMap, required this.toMap});

  final JsonFile _file;
  final T Function(JsonRow) fromMap;
  final JsonRow Function(T) toMap;
  Future<void> _lastWrite = Future.value();

  Future<List<T>> read() async {
    final rows = await _file.read() as List<Object?>? ?? const [];
    return [for (final row in rows) fromMap(row! as JsonRow)];
  }

  Future<void> write(List<T> items) {
    // One after another, so an older save never lands last.
    final write = _lastWrite.then(
      (_) => _file.write([for (final item in items) toMap(item)]),
    );
    _lastWrite = write.catchError((Object _) {});
    return write;
  }
}
