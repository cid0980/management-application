// A scanned ID card's address in the customer's Address, City and Pincode
// boxes: filled when empty, asked about when different (owner, 2026-12-22).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/customers/aadhaar_text.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/address_fields.dart';
import 'package:fm_shop/ui/widgets/id_card_address.dart';

const _card = AadhaarDetails(
  name: 'Rajesh Kumar',
  number: '123456789012',
  address: '12 Gandhi Road, Karungalpalayam, Erode, Tamil Nadu - 638003',
  pincode: '638003',
);

Future<TextEditingController> _pump(WidgetTester tester, String start) async {
  tester.view.physicalSize = const Size(520, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final box = TextEditingController(text: start);
  addTearDown(box.dispose);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: [
              AddressFields(controller: box, keyPrefix: 'addr'),
              TextButton(
                key: const Key('scan'),
                onPressed: () => takeIdCardAddress(context, box, _card),
                child: const Text('Scan'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return box;
}

String _boxText(WidgetTester tester, String key) => tester
    .widget<TextField>(find.byKey(Key('addr-$key')))
    .controller!
    .text;

void main() {
  testWidgets('an empty address is filled, in the right boxes', (
    tester,
  ) async {
    final box = await _pump(tester, '');
    await tester.tap(find.byKey(const Key('scan')));
    await tester.pumpAndSettle();
    expect(find.text('Use the address from the ID card?'), findsNothing);
    expect(box.text, '12 Gandhi Road, Karungalpalayam, Erode - 638003');
    expect(_boxText(tester, 'line'), '12 Gandhi Road, Karungalpalayam');
    expect(_boxText(tester, 'city'), 'Erode');
    expect(_boxText(tester, 'pincode'), '638003');
  });

  testWidgets('a different address is asked about; yes uses the card\'s', (
    tester,
  ) async {
    final box = await _pump(tester, '7 Lake Road, Salem');
    await tester.tap(find.byKey(const Key('scan')));
    await tester.pumpAndSettle();
    expect(find.text('Use the address from the ID card?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('id-address-use')));
    await tester.pumpAndSettle();
    expect(box.text, '12 Gandhi Road, Karungalpalayam, Erode - 638003');
    expect(_boxText(tester, 'city'), 'Erode');
  });

  testWidgets('"Keep the saved one" leaves their address', (tester) async {
    final box = await _pump(tester, '7 Lake Road, Salem');
    await tester.tap(find.byKey(const Key('scan')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'The ID card says 12 Gandhi Road, Karungalpalayam, Erode - 638003. '
        'The saved address is 7 Lake Road, Salem.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Keep the saved one'));
    await tester.pumpAndSettle();
    expect(box.text, '7 Lake Road, Salem');
    expect(_boxText(tester, 'city'), 'Salem');
  });

  testWidgets('the same address is not asked about', (tester) async {
    final box = await _pump(
      tester,
      '12 Gandhi Road, Karungalpalayam, Erode - 638003',
    );
    await tester.tap(find.byKey(const Key('scan')));
    await tester.pumpAndSettle();
    expect(find.text('Use the address from the ID card?'), findsNothing);
    expect(box.text, '12 Gandhi Road, Karungalpalayam, Erode - 638003');
  });
}
