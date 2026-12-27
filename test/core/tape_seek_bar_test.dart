import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/core/widgets/tape_seek_bar.dart';

void main() {
  final seeks = <Duration>[];
  setUp(seeks.clear);

  Future<void> show(WidgetTester tester, Duration duration) =>
      tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 200,
              child: TapeSeekBar(
                position: const Duration(seconds: 25),
                duration: duration,
                onSeek: (position) async => seeks.add(position),
              ),
            ),
          ),
        ),
      );

  Finder strip() => find.descendant(
    of: find.byType(TapeSeekBar),
    matching: find.byType(GestureDetector),
  );

  testWidgets('tapping the middle goes to the middle', (tester) async {
    await show(tester, const Duration(seconds: 100));
    await tester.tapAt(tester.getCenter(strip()));
    expect(seeks, [const Duration(seconds: 50)]);
  });

  testWidgets('dragging shows the new time and seeks once', (tester) async {
    await show(tester, const Duration(seconds: 100));
    final finger = await tester.startGesture(tester.getCenter(strip()));
    await finger.moveBy(const Offset(30, 0));
    await finger.moveBy(const Offset(400, 0));
    await tester.pump();
    expect(seeks, isEmpty);
    expect(find.text('1:40'), findsNWidgets(2));
    await finger.up();
    await tester.pump();
    expect(seeks, [const Duration(seconds: 100)]);
  });

  testWidgets('does nothing before the length is known', (tester) async {
    await show(tester, Duration.zero);
    await tester.tapAt(tester.getCenter(strip()));
    expect(seeks, isEmpty);
  });

  testWidgets('a screen reader can move it', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, const Duration(seconds: 100));
    final node = find.semantics.byValue('0:25 of 1:40');
    tester.semantics.increase(node);
    tester.semantics.decrease(node);
    expect(seeks, [const Duration(seconds: 35), const Duration(seconds: 15)]);
    handle.dispose();
  });
}
