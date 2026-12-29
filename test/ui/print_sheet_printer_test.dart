// Owner, 28 Dec 2026: staff saw "No label printer chosen. Pick one in
// Settings." or "Bluetooth is off" on the record pages and could do nothing,
// as Settings is the owner's. The Print sticker sheet now has the printer.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/printing/label_printer_prefs.dart';
import 'package:fm_shop/data/printing/print_look_store.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/ui/widgets/input_sheet.dart';
import 'package:fm_shop/ui/widgets/label_print_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Calls {
  bool on;
  int asked = 0;
  int picks = 0;
  _Calls({this.on = true});
}

Future<LabelPrinterPrefs> _pump(WidgetTester tester, _Calls calls) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final store = PrintLookStore(await SharedPreferences.getInstance());
  final printer = LabelPrinterPrefs();
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => FilledButton(
            key: const Key('ask'),
            onPressed: () => showInputSheet<LabelPrintChoice>(
              context: context,
              builder: (_) => LabelPrintSheet(
            store: store,
            use: StickerUse.secondHand,
            printer: printer,
            bluetoothOn: () async => calls.on,
            askBluetoothOn: () async {
              calls.asked++;
              calls.on = true;
            },
            pickPrinter: (_) async {
              calls.picks++;
              await printer.setPrinter(address: 'AA:BB', name: 'LD0801');
            },
          ),
            ),
            child: const Text('Ask'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('ask')));
  await tester.pumpAndSettle();
  return printer;
}

void main() {
  testWidgets('no printer yet: the sheet picks one, and then names it', (
    tester,
  ) async {
    final calls = _Calls();
    await _pump(tester, calls);
    expect(find.byKey(const Key('lp-printer-none')), findsOneWidget);
    expect(find.text('No printer on this phone yet'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lp-printer-action')));
    await tester.pumpAndSettle();
    expect(calls.picks, 1);
    expect(find.byKey(const Key('lp-printer')), findsOneWidget);
    expect(find.text('LD0801'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
  });

  testWidgets('Bluetooth off: the sheet asks the phone to turn it on', (
    tester,
  ) async {
    final calls = _Calls(on: false);
    final printer = await _pump(tester, calls);
    await printer.setPrinter(address: 'AA:BB', name: 'LD0801');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lp-printer-off')), findsOneWidget);
    expect(find.text('Bluetooth is off'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lp-printer-action')));
    await tester.pumpAndSettle();
    expect(calls.asked, 1);
    expect(find.byKey(const Key('lp-printer')), findsOneWidget);
  });
}
