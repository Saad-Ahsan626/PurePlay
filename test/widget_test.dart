import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/app/app.dart';

void main() {
  testWidgets('library shows the songs section above the videos section', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: PurePlayApp()));

    expect(find.text('PurePlay'), findsOneWidget);
    expect(find.text('Your songs will appear here'), findsOneWidget);
    expect(find.text('Your videos will appear here'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Songs')).dy,
      lessThan(tester.getTopLeft(find.text('Videos')).dy),
    );
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('library fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const ProviderScope(child: PurePlayApp()));

    expect(tester.takeException(), isNull);
  });
}
