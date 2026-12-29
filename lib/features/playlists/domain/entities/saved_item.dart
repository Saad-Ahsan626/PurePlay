/// A song or video in one of your lists.
///
/// Android gives a file a new [id] when it moves, so the [name] and [size] are
/// kept too, to find the same file again. [size] is the length in milliseconds
/// for a song, and bytes for a video.
class SavedItem {
  const SavedItem({required this.id, required this.name, required this.size});

  final int id;
  final String name;
  final int size;

  @override
  bool operator ==(Object other) =>
      other is SavedItem &&
      other.id == id &&
      other.name == name &&
      other.size == size;

  @override
  int get hashCode => Object.hash(id, name, size);
}

/// Finds saved items among the files that are on the phone now.
class SavedItemFinder {
  SavedItemFinder(Iterable<SavedItem> library) {
    for (final item in library) {
      _byId[item.id] = item;
      _byFile.putIfAbsent((item.name, item.size), () => item);
    }
  }

  final _byId = <int, SavedItem>{};
  final _byFile = <(String, int), SavedItem>{};

  /// Null when the file is gone.
  ///
  /// The id alone is not enough, because Android can give it to another file.
  /// The name may change when a file is renamed or its tags are edited.
  SavedItem? find(SavedItem saved) {
    final sameId = _byId[saved.id];
    if (sameId != null &&
        (sameId.name == saved.name || sameId.size == saved.size)) {
      return sameId;
    }
    return _byFile[(saved.name, saved.size)];
  }

  /// When another file has the id of a missing one, the missing one gets an id
  /// that no file can have. It can still be found by its name and size.
  SavedItem _withFreeId(SavedItem missing) => _byId.containsKey(missing.id)
      ? SavedItem(id: -missing.id, name: missing.name, size: missing.size)
      : missing;

  /// Points every row to where its file is now. Rows whose file is gone stay as
  /// they are, because a memory card may come back. Returns [rows] itself when
  /// nothing moved.
  List<T> relink<T>(
    List<T> rows, {
    required SavedItem Function(T) itemOf,
    required T Function(T, SavedItem) moveTo,
  }) {
    final seen = <int>{};
    var changed = false;
    final result = <T>[];
    for (final row in rows) {
      final before = itemOf(row);
      final now = find(before) ?? _withFreeId(before);
      if (now != before) changed = true;
      if (seen.add(now.id)) {
        result.add(now == before ? row : moveTo(row, now));
      } else {
        changed = true; // Two rows turned out to be the same file.
      }
    }
    return changed ? result : rows;
  }
}
