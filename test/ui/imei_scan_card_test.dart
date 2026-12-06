// The scan at the top of every IMEI form: scan, and the boxes below fill in.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/firestore_tac_registry.dart';
import 'package:fm_shop/domain/devices/tac_registry.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/imei_scan_card.dart';
import 'package:provider/provider.dart';

class _Harness extends StatefulWidget {
  const _Harness({required this.scanned, this.brand = '', this.model = ''});

  final (String, String?)? scanned;
  final String brand;
  final String model;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  final status = ImeiScanStatus();
  late final imei = TextEditingController();
  late final imei2 = TextEditingController();
  late final brand = TextEditingController(text: widget.brand);
  late final model = TextEditingController(text: widget.model);

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      ImeiScanCard(
        status: status,
        scan: (_) async => widget.scanned,
        onImei: (a, b) {
          imei.text = a;
          if (b != null) imei2.text = b;
        },
        onFill: (b, m) {
          if (b != null) brand.text = b;
          if (m != null) model.text = m;
        },
        brand: () => brand.text,
        model: () => model.text,
        shopBrands: () => const ['Samsung', 'OnePlus'],
      ),
      for (final (k, c) in [
        ('imei', imei),
        ('imei2', imei2),
        ('brand', brand),
        ('model', model),
      ])
        TextField(key: Key('box-$k'), controller: c),
    ],
  );
}

Future<_HarnessState> _pump(
  WidgetTester tester, {
  required (String, String?)? scanned,
  String brand = '',
  String model = '',
  TacRegistry? tacs,
}) async {
  tester.view.physicalSize = const Size(420, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  Widget app = MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: _Harness(scanned: scanned, brand: brand, model: model),
    ),
  );
  if (tacs != null) app = Provider<TacRegistry>.value(value: tacs, child: app);
  await tester.pumpWidget(app);
  return tester.state<_HarnessState>(find.byType(_Harness));
}

String text(WidgetTester tester, String key) =>
    tester.widget<TextField>(find.byKey(Key('box-$key'))).controller!.text;

Future<void> scan(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('imei-scan-top')));
  await tester.pumpAndSettle();
}

FirestoreTacRegistry table(Map<String, Object?>? row) =>
    FirestoreTacRegistry(fetch: (_) async => row);

void main() {
  testWidgets('before a scan it says what to do and offers the button', (
    tester,
  ) async {
    await _pump(tester, scanned: null, tacs: table(null));
    expect(find.text('Scan the IMEI first'), findsOneWidget);
    expect(find.text('Scan IMEI'), findsOneWidget);
    expect(find.byKey(const Key('imei-top-number')), findsNothing);
  });

  testWidgets('a scan fills the IMEI, brand and model below', (tester) async {
    await _pump(
      tester,
      scanned: ('359999111234567', null),
      tacs: table({'brand': 'SAMSUNG', 'specs': 'Galaxy M35 SM-M356B 2024'}),
    );
    await scan(tester);
    expect(text(tester, 'imei'), '359999111234567');
    expect(text(tester, 'brand'), 'Samsung');
    expect(text(tester, 'model'), 'Galaxy M35 SM-M356B 2024');
    expect(
      find.textContaining('Model found: Samsung Galaxy M35'),
      findsOneWidget,
    );
    expect(find.text('Scan again'), findsOneWidget);
  });

  testWidgets('a box with two IMEIs fills both', (tester) async {
    await _pump(
      tester,
      scanned: ('359999111234567', '359999111234575'),
      tacs: table(null),
    );
    await scan(tester);
    expect(text(tester, 'imei'), '359999111234567');
    expect(text(tester, 'imei2'), '359999111234575');
  });

  testWidgets('the shop spelling of the brand is used', (tester) async {
    await _pump(
      tester,
      scanned: ('359999111234567', null),
      tacs: table({'brand': 'ONEPLUS', 'specs': 'Nord CE 4'}),
    );
    await scan(tester);
    expect(text(tester, 'brand'), 'OnePlus');
  });

  testWidgets('typed words are never replaced; the card says so and offers '
      'the list', (tester) async {
    await _pump(
      tester,
      scanned: ('359999111234567', null),
      brand: 'Vivo',
      model: 'T2x',
      tacs: table({'brand': 'SAMSUNG', 'specs': 'Galaxy M35'}),
    );
    await scan(tester);
    expect(text(tester, 'brand'), 'Vivo');
    expect(text(tester, 'model'), 'T2x');
    expect(
      find.textContaining('The list says Samsung Galaxy M35'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('imei-top-use')));
    await tester.pumpAndSettle();
    expect(text(tester, 'brand'), 'Samsung');
    expect(text(tester, 'model'), 'Galaxy M35');
    expect(find.byKey(const Key('imei-top-use')), findsNothing);
  });

  testWidgets('a model not in the list says to type it, and leaves the boxes '
      'alone', (tester) async {
    await _pump(tester, scanned: ('359999111234567', null), tacs: table(null));
    await scan(tester);
    expect(text(tester, 'imei'), '359999111234567');
    expect(text(tester, 'brand'), '');
    expect(find.textContaining('not in the list yet'), findsOneWidget);
  });

  testWidgets('a list that cannot be reached says so, and the IMEI still '
      'goes in', (tester) async {
    await _pump(
      tester,
      scanned: ('359999111234567', null),
      tacs: FirestoreTacRegistry(fetch: (_) async => throw 'offline'),
    );
    await scan(tester);
    expect(text(tester, 'imei'), '359999111234567');
    expect(
      find.textContaining('Could not check the model list'),
      findsOneWidget,
    );
  });

  testWidgets('with no model list at all the IMEI still goes in', (
    tester,
  ) async {
    await _pump(tester, scanned: ('359999111234567', null));
    await scan(tester);
    expect(text(tester, 'imei'), '359999111234567');
    expect(find.byKey(const Key('imei-top-result')), findsNothing);
  });

  testWidgets('a number whose last digit does not add up is flagged', (
    tester,
  ) async {
    await _pump(tester, scanned: ('359999111234568', null), tacs: table(null));
    await scan(tester);
    expect(find.byKey(const Key('imei-top-digit')), findsOneWidget);
  });

  testWidgets('closing the camera without a scan changes nothing', (
    tester,
  ) async {
    await _pump(
      tester,
      scanned: null,
      tacs: table({'brand': 'A', 'specs': 'B'}),
    );
    await scan(tester);
    expect(text(tester, 'imei'), '');
    expect(find.byKey(const Key('imei-top-number')), findsNothing);
  });
}
