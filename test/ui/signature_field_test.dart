import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:fm_shop/ui/widgets/signature_pad.dart';

/// Board "Sign A" (owner, 2026-12-21): the box is the one way to sign, and
/// the signing page has a close button on top and Done at the bottom.
void main() {
  Future<List<String?>> pump(WidgetTester tester) async {
    final changes = <String?>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GreenWhiteForm(
          child: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SignatureField(
                value: changes.isEmpty ? null : changes.last,
                onChanged: (v) => setState(() => changes.add(v)),
              ),
            ),
          ),
        ),
      ),
    );
    return changes;
  }

  testWidgets('one box, no second "Sign full screen" button', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('signature-pad')), findsOneWidget);
    expect(find.byKey(const Key('signature-fullscreen')), findsNothing);
    expect(find.text('Sign full screen'), findsNothing);
    expect(find.text('Tap to sign'), findsOneWidget);
  });

  testWidgets('the box opens the signing page: Done waits for a signature, '
      'close leaves it unsigned', (tester) async {
    final changes = await pump(tester);
    await tester.tap(find.byKey(const Key('signature-pad')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('signature-full-pad')), findsOneWidget);
    final done = tester.widget<FilledButton>(
      find.byKey(const Key('signature-done')),
    );
    expect(done.onPressed, isNull);
    await tester.tap(find.byKey(const Key('signature-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('signature-full-pad')), findsNothing);
    expect(changes, isEmpty);
  });

  testWidgets('a stroke on the page, then Done, signs the box', (tester) async {
    final changes = await pump(tester);
    await tester.tap(find.byKey(const Key('signature-pad')));
    await tester.pumpAndSettle();
    final pad = find.descendant(
      of: find.byKey(const Key('signature-full-pad')),
      matching: find.byKey(const Key('signature-pad')),
    );
    // Making the picture takes real time, not test time.
    await tester.runAsync(() async {
      await tester.drag(pad, const Offset(120, 40));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('signature-done')));
    await tester.pumpAndSettle();
    expect(changes.single, startsWith('data:image/png;base64,'));
  });
}
