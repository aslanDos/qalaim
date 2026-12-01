import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:qalaim/features/counter/pages/counter_page.dart';

void main() {
  testWidgets('Counter increments through the page-scoped Cubit', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CounterPage()));

    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
