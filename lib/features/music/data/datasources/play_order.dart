/// Finds the item [step] places away from [current] in [order].
///
/// [order] holds item indexes in the order they play. With [wrap] the search
/// continues from the other end. Items in [skip] are passed over. Returns null
/// when nothing is left to play.
int? findInOrder(
  List<int> order, {
  required int current,
  required int step,
  required bool wrap,
  Set<int> skip = const {},
}) {
  final start = order.indexOf(current);
  if (start < 0) return null;
  for (var moved = 1; moved <= order.length; moved++) {
    var place = start + step * moved;
    if (place < 0 || place >= order.length) {
      if (!wrap) return null;
      place %= order.length;
    }
    if (!skip.contains(order[place])) return order[place];
  }
  return null;
}
