// Buttons go in the same places on every page (owner, 2026-12-22: "the
// buttons placements ... not looks good with app theme"): a second act is as
// wide as the page, a box's own small act sits at the box's right end just
// under it, with clear space before the next box.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/widgets/page_buttons.dart';

Widget _page(Widget child) => MaterialApp(
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [child],
      ),
    ),
  ),
);

void main() {
  testWidgets('a wide button is as wide as the page, even in a column that '
      'does not stretch', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _page(
        WideButton(
          key: const Key('wide'),
          label: 'Print all payslips',
          icon: Icons.print,
          onPressed: () => taps++,
        ),
      ),
    );
    final page = tester.getSize(find.byType(Column)).width;
    expect(tester.getSize(find.byKey(const Key('wide'))).width, page);
    await tester.tap(find.text('Print all payslips'));
    expect(taps, 1);
  });

  testWidgets('a box action sits at the box\'s right end, under it, and the '
      'next box starts clear of it', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _page(
        SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UnderBox(
                action: BoxAction(
                  key: const Key('reset'),
                  label: 'Use the standard wording',
                  onPressed: () => taps++,
                ),
                child: const TextField(key: Key('box')),
              ),
              const TextField(key: Key('next')),
            ],
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byKey(const Key('box')));
    final reset = tester.getRect(find.byKey(const Key('reset')));
    final next = tester.getRect(find.byKey(const Key('next')));
    expect(reset.right, closeTo(box.right, 0.5));
    expect(reset.top, greaterThanOrEqualTo(box.bottom));
    expect(
      next.top - reset.bottom,
      greaterThanOrEqualTo(ButtonGap.section),
    );
    await tester.tap(find.byKey(const Key('reset')));
    expect(taps, 1);
  });

  test('no page floats a half-width button on its own line again', () {
    // An Align around a plain button left it as a loose pill (the
    // screenshots of 22 Dec). Use WideButton, or BoxAction for a box's own
    // small act.
    final loose = RegExp(
      r'Align\(\s*alignment:[^,]+,\s*child:\s*(TextButton|OutlinedButton|'
      r'FilledButton)(\.icon)?\(',
    );
    // Designed on purpose: the login's "Forgot password?" link. Bill and
    // print details is being redesigned on its own (owner, 2026-12-22).
    const allowed = ['login_screen.dart', 'print_details_section.dart'];
    final found = <String>[];
    for (final e in Directory('lib/ui/screens').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      if (allowed.any(e.path.endsWith)) continue;
      final src = e.readAsStringSync();
      for (final m in loose.allMatches(src)) {
        final line = '\n'.allMatches(src.substring(0, m.start)).length + 1;
        found.add('${e.path}:$line');
      }
    }
    // The punch card's Set up is a small pill by design (attendance).
    found.removeWhere((f) => f.contains('attendance_screens.dart') &&
        File(f.split(':').first)
            .readAsLinesSync()
            .skip(int.parse(f.split(':').last) - 1)
            .take(8)
            .any((l) => l.contains('punch-setup')));
    expect(found, isEmpty, reason: 'use WideButton or BoxAction: $found');
  });
}
