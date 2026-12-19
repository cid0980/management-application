import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/widgets/count_up.dart';

/// The numbers that run up in Home's today's sales box.
void main() {
  late CountUpMemory visit;
  setUp(() => visit = CountUpMemory());

  Widget page(num? value) => MaterialApp(
    home: value == null
        ? const Text('scrolled off')
        : CountUp(
            memory: visit,
            id: 'a',
            value: value,
            builder: (n) => Text('$n'),
          ),
  );

  testWidgets('scrolled off and back on: the number is there at once', (
    tester,
  ) async {
    await tester.pumpWidget(page(500));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('500'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('500'), findsOneWidget);

    await tester.pumpWidget(page(null));
    await tester.pumpWidget(page(500));
    expect(find.text('500'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('500'), findsOneWidget);
  });

  testWidgets(
    'changed while scrolled off: runs from the old number, not from 0',
    (tester) async {
      await tester.pumpWidget(page(500));
      await tester.pumpAndSettle();
      await tester.pumpWidget(page(null));
      await tester.pumpWidget(page(800));
      expect(find.text('500'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('800'), findsOneWidget);
    },
  );

  testWidgets('a new visit runs up from 0 again', (tester) async {
    await tester.pumpWidget(page(500));
    await tester.pumpAndSettle();
    visit = CountUpMemory();
    await tester.pumpWidget(page(500));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('500'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('500'), findsOneWidget);
  });
}
