import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// R-13 (owner, 2026-12-21): a message with a button ("Open") stayed on
/// screen for good and sat over the page's main button. Flutter keeps such a
/// message unless it says `persist: false`, so every one in the app must.
void main() {
  test('every message with a button says persist: false', () {
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final f in files) {
      final s = f.readAsStringSync();
      for (final m in RegExp(r'SnackBarAction\(').allMatches(s)) {
        final start = s.lastIndexOf('SnackBar(', m.start);
        final block = s.substring(start, m.start);
        if (!block.contains('persist: false')) {
          final line = '\n'.allMatches(s.substring(0, m.start)).length + 1;
          offenders.add('${f.path}:$line');
        }
      }
    }
    expect(offenders, isEmpty);
  });

  testWidgets('a message with a button goes away by itself', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  persist: false,
                  content: const Text('Saved'),
                  action: SnackBarAction(label: 'Open', onPressed: () {}),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });
}
