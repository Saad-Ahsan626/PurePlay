enum MediaSort {
  newest('Newest'),
  name('Name'),
  longest('Longest');

  const MediaSort(this.label);

  final String label;
}

/// Keeps the items whose [searchText] has every word of [query], then sorts.
List<T> searchAndSort<T>(
  Iterable<T> items, {
  required String query,
  required MediaSort sort,
  required String Function(T) name,
  required String Function(T) searchText,
  required DateTime Function(T) addedAt,
  required Duration Function(T) duration,
}) {
  final words = query.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((word) => word.isEmpty);
  final found = words.isEmpty
      ? items.toList()
      : items.where((item) {
          final text = searchText(item).toLowerCase();
          return words.every(text.contains);
        }).toList();

  int byName(T a, T b) =>
      name(a).toLowerCase().compareTo(name(b).toLowerCase());
  int orName(int order, T a, T b) => order != 0 ? order : byName(a, b);

  return found..sort(
    (a, b) => switch (sort) {
      MediaSort.newest => orName(addedAt(b).compareTo(addedAt(a)), a, b),
      MediaSort.name => byName(a, b),
      MediaSort.longest => orName(duration(b).compareTo(duration(a)), a, b),
    },
  );
}
