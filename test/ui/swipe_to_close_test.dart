import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/discard_guard.dart';

/// A form in a sheet, guarded like every real form.
class _SheetForm extends StatefulWidget {
  const _SheetForm();

  @override
  State<_SheetForm> createState() => _SheetFormState();
}

class _SheetFormState extends State<_SheetForm> with DiscardGuard<_SheetForm> {
  final _box = TextEditingController();

  @override
  void dispose() {
    _box.dispose();
    super.dispose();
  }

  @override
  String formState() => _box.text;

  @override
  Widget build(BuildContext context) => guardClose(
    SizedBox(
      height: 500,
      child: Column(
        children: [
          const SizedBox(height: 60, child: Text('Title')),
          TextField(key: const Key('box'), controller: _box),
        ],
      ),
    ),
    onClose: closeForm,
  );
}

/// Owner, 2026-12-21: a swipe down closes a form sheet, through the same
/// question as Back and the X.
void main() {
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open'),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                enableDrag: false,
                builder: (_) => const _SheetForm(),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
  }

  testWidgets('nothing typed: a swipe down from the top closes it', (
    tester,
  ) async {
    await open(tester);
    await tester.drag(find.text('Title'), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(find.byType(_SheetForm), findsNothing);
  });

  testWidgets('a short pull springs back', (tester) async {
    await open(tester);
    await tester.drag(find.text('Title'), const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(find.byType(_SheetForm), findsOneWidget);
  });

  // Owner, 2026-12-21: moving only the form inside the sheet left a white
  // gap; the whole sheet follows the finger, and the form stays in it.
  testWidgets('while pulled, the whole sheet moves with the form in it', (
    tester,
  ) async {
    await open(tester);
    final sheet = find.byType(BottomSheet);
    final sheetTop = tester.getTopLeft(sheet).dy;
    final formTop = tester.getTopLeft(find.text('Title')).dy;
    final pull = await tester.startGesture(
      tester.getCenter(find.text('Title')),
    );
    await pull.moveBy(const Offset(0, 30));
    await pull.moveBy(const Offset(0, 30));
    await tester.pump();
    final moved = tester.getTopLeft(sheet).dy - sheetTop;
    expect(moved, greaterThan(40));
    // The form moved exactly as far as its sheet: no gap opens inside.
    expect(tester.getTopLeft(find.text('Title')).dy - formTop, moved);
    await pull.up();
    await tester.pumpAndSettle();
    // Not far enough: back to the top.
    expect(find.byType(_SheetForm), findsOneWidget);
    expect(tester.getTopLeft(sheet).dy, sheetTop);
  });

  testWidgets('something typed: the swipe asks first, and Keep editing '
      'keeps the form', (tester) async {
    await open(tester);
    final sheetTop = tester.getTopLeft(find.byType(BottomSheet)).dy;
    await tester.enterText(find.byKey(const Key('box')), 'Ravi');
    await tester.pumpAndSettle();
    await tester.drag(find.text('Title'), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('discard-confirm')), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.byType(_SheetForm), findsOneWidget);
    // Back up at the top, not left half way down.
    expect(tester.getTopLeft(find.byType(BottomSheet)).dy, sheetTop);
    expect(find.text('Ravi'), findsOneWidget);
  });
}
