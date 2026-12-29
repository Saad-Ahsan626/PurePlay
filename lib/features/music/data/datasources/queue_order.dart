import 'package:just_audio/just_audio.dart';

/// The shuffled order of the queue. A whole list is mixed, but a song that is
/// added by itself goes where the user asked for it.
class QueueOrder extends DefaultShuffleOrder {
  QueueOrder({super.random});

  /// The index of the song that the next added one comes after. Null puts it
  /// at the end.
  int? follow;

  @override
  void insert(int index, int count) {
    final isWholeList = indices.isEmpty || count > 1;
    super.insert(index, count);
    if (isWholeList) return;
    indices.remove(index);
    // Inserting may have moved the song it follows.
    final before = follow;
    final place = before == null
        ? -1
        : indices.indexOf(before >= index ? before + 1 : before);
    indices.insert(place < 0 ? indices.length : place + 1, index);
  }
}
