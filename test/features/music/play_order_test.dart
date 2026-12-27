import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/features/music/data/datasources/play_order.dart';

void main() {
  int? find(
    int current, {
    int step = 1,
    bool wrap = false,
    Set<int> skip = const {},
  }) => findInOrder(
    [2, 0, 1],
    current: current,
    step: step,
    wrap: wrap,
    skip: skip,
  );

  test('follows the play order both ways', () {
    expect(find(2), 0);
    expect(find(1, step: -1), 0);
  });

  test('stops at the ends unless it wraps', () {
    expect(find(1), isNull);
    expect(find(1, wrap: true), 2);
    expect(find(2, step: -1), isNull);
    expect(find(2, step: -1, wrap: true), 1);
  });

  test('passes over broken songs', () {
    expect(find(2, skip: {0}), 1);
    expect(find(2, skip: {0, 1}), isNull);
  });

  test('gives up when every song is broken', () {
    expect(find(2, wrap: true, skip: {0, 1, 2}), isNull);
  });

  test('an unknown current item has no neighbour', () {
    expect(find(7, wrap: true), isNull);
  });
}
