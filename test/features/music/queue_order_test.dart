import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/features/music/data/datasources/queue_order.dart';

void main() {
  /// Five songs, mixed, with song 2 playing.
  QueueOrder mixed(int seed) => QueueOrder(random: Random(seed))
    ..insert(0, 5)
    ..shuffle(initialIndex: 2);

  test('the next song follows the current one', () {
    for (var seed = 0; seed < 20; seed++) {
      final order = mixed(seed);
      order
        ..follow = 2
        ..insert(3, 1);
      expect(order.indices.take(2), [2, 3]);
      expect(order.indices.toSet(), {0, 1, 2, 3, 4, 5});
    }
  });

  test('without a song to follow it goes to the end', () {
    for (var seed = 0; seed < 20; seed++) {
      final order = mixed(seed);
      order
        ..follow = null
        ..insert(5, 1);
      expect(order.indices.last, 5);
      expect(order.indices.toSet(), {0, 1, 2, 3, 4, 5});
    }
  });
}
