import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/customers/aadhaar_text.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/id_proof_field.dart';

const _front = '''
Government of India
Rajesh Kumar
DOB: 12/05/1990
Male
1234 5678 9012
''';
const _back = '''
Address:
S/O: Murugan, 12 Gandhi Road,
Erode, Tamil Nadu - 638003
1234 5678 9012
''';

Future<TextEditingController> _pump(
  WidgetTester tester, {
  String start = '',
  Future<String?> Function()? readCard,
  Future<String?> Function()? readCardFromGallery,
  void Function(AadhaarDetails)? onScanned,
  String? savedTo,
}) async {
  tester.view.physicalSize = const Size(520, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final c = TextEditingController(text: start);
  addTearDown(c.dispose);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: IdProofField(
            controller: c,
            keyPrefix: 'idp',
            readCard: readCard,
            readCardFromGallery: readCardFromGallery,
            savedTo: savedTo,
            onScanned: onScanned == null ? null : (d) => onScanned(d),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return c;
}

/// The kind of card, the way a person picks it: the start of the box, then
/// the list.
Future<void> _type(WidgetTester tester, String type) async {
  final kind = find.byKey(const Key('idp-type'));
  await tester.ensureVisible(kind);
  await tester.tap(kind);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('idp-type-$type')));
  await tester.pumpAndSettle();
}

TextField _box(WidgetTester tester) =>
    tester.widget<TextField>(find.byKey(const Key('idp')));

void main() {
  testWidgets('the kind is at the start of the number box; picked again, it '
      'is cleared and the number stays', (tester) async {
    final c = await _pump(tester);
    expect(find.text('ID type'), findsOneWidget);
    await _type(tester, 'PAN');
    expect(find.text('PAN'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('idp')), 'ABCDE1234F');
    expect(c.text, 'PAN ABCDE1234F');
    await _type(tester, 'PAN');
    expect(find.text('ID type'), findsOneWidget);
    expect(c.text, 'ABCDE1234F');
  });

  testWidgets('Aadhaar: number pad, digits only, twelve at most', (
    tester,
  ) async {
    await _pump(tester);
    await _type(tester, 'Aadhaar');
    await tester.pumpAndSettle();
    expect(_box(tester).keyboardType, TextInputType.number);

    await tester.enterText(find.byKey(const Key('idp')), '12ab34 56789012999');
    await tester.pumpAndSettle();
    // Letters and spaces are dropped; the thirteenth digit is cut off.
    expect(_box(tester).controller!.text, '123456789012');
  });

  // R-9 (owner, 2026-12-21): "12/12" stayed on screen for good.
  testWidgets('the count shows while typing and goes once the number is '
      'full', (tester) async {
    await _pump(tester);
    await _type(tester, 'Aadhaar');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('idp')));
    await tester.enterText(find.byKey(const Key('idp')), '12345');
    await tester.pumpAndSettle();
    expect(find.text('5/12'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('idp')), '123456789012');
    await tester.pumpAndSettle();
    expect(find.text('12/12'), findsNothing);
  });

  testWidgets('a short Aadhaar says so while typing; twelve is accepted', (
    tester,
  ) async {
    final c = await _pump(tester);
    await _type(tester, 'Aadhaar');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('idp')), '12345');
    await tester.pumpAndSettle();
    expect(find.text('An Aadhaar number is exactly 12 digits'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('idp')), '123456789012');
    await tester.pumpAndSettle();
    expect(find.text('An Aadhaar number is exactly 12 digits'), findsNothing);
    expect(c.text, 'Aadhaar 123456789012');
  });

  testWidgets('PAN opens the letter keyboard and is shouted in capitals', (
    tester,
  ) async {
    final c = await _pump(tester);
    await _type(tester, 'PAN');
    await tester.pumpAndSettle();
    expect(_box(tester).keyboardType, TextInputType.text);
    await tester.enterText(find.byKey(const Key('idp')), 'abcde1234f');
    await tester.pumpAndSettle();
    expect(c.text, 'PAN ABCDE1234F');
  });

  testWidgets('an old saved proof shows as it was, without a complaint', (
    tester,
  ) async {
    await _pump(tester, start: 'Aadhaar 4412');
    expect(_box(tester).controller!.text, '4412');
    expect(find.text('An Aadhaar number is exactly 12 digits'), findsNothing);
  });

  testWidgets(
    'a proof set from outside (a picked customer) refills the boxes',
    (tester) async {
      final c = await _pump(tester);
      c.text = 'PAN ABCDE1234F';
      await tester.pumpAndSettle();
      expect(_box(tester).controller!.text, 'ABCDE1234F');
    },
  );

  testWidgets('scanning front and back fills the number after a check', (
    tester,
  ) async {
    var reads = 0;
    AadhaarDetails? got;
    final c = await _pump(
      tester,
      readCard: () async => reads++ == 0 ? _front : _back,
      onScanned: (d) => got = d,
    );
    await _type(tester, 'Aadhaar');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('idp-scan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('idp-scan-go'))); // front
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('idp-scan-go'))); // back
    await tester.pumpAndSettle();

    // Checked by the person before it is kept.
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('idp-scan-name')))
          .controller!
          .text,
      'Rajesh Kumar',
    );
    await tester.enterText(find.byKey(const Key('idp-scan-name')), 'Rajesh K');
    await tester.ensureVisible(find.byKey(const Key('idp-scan-use')));
    await tester.tap(find.byKey(const Key('idp-scan-use')));
    await tester.pumpAndSettle();

    expect(c.text, 'Aadhaar 123456789012');
    expect(got!.name, 'Rajesh K');
    expect(got!.relative, 'Murugan');
    expect(got!.address, contains('12 Gandhi Road'));
    expect(got!.toText(), contains('Date of birth: 12/05/1990'));
  });

  testWidgets('a card photo can be read from the gallery too', (tester) async {
    var camera = 0;
    var gallery = 0;
    AadhaarDetails? got;
    final c = await _pump(
      tester,
      readCard: () async {
        camera++;
        return _back;
      },
      readCardFromGallery: () async {
        gallery++;
        return _front;
      },
      onScanned: (d) => got = d,
    );
    await _type(tester, 'Aadhaar');
    await tester.tap(find.byKey(const Key('idp-scan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('idp-scan-gallery'))); // front
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('idp-scan-go'))); // back
    await tester.pumpAndSettle();
    expect(gallery, 1);
    expect(camera, 1);
    await tester.ensureVisible(find.byKey(const Key('idp-scan-use')));
    await tester.tap(find.byKey(const Key('idp-scan-use')));
    await tester.pumpAndSettle();
    expect(c.text, 'Aadhaar 123456789012');
    expect(got!.name, 'Rajesh Kumar');
  });

  testWidgets('a photo with nothing readable says so and keeps nothing', (
    tester,
  ) async {
    AadhaarDetails? got;
    final c = await _pump(
      tester,
      readCard: () async => '~~ ##',
      onScanned: (d) => got = d,
    );
    await _type(tester, 'Aadhaar');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('idp-scan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('idp-scan-go')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('idp-scan-skip'))); // no back
    await tester.pumpAndSettle();
    expect(find.textContaining('Nothing could be read'), findsOneWidget);
    expect(got, isNull);
    expect(c.text, 'Aadhaar');
  });

  group('the other cards the camera can read', () {
    Future<void> scan(
      WidgetTester tester,
      String type, {
      int photos = 2,
    }) async {
      await _type(tester, type);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('idp-scan')));
      await tester.pumpAndSettle();
      for (var i = 0; i < photos; i++) {
        await tester.tap(find.byKey(const Key('idp-scan-go')));
        await tester.pumpAndSettle();
      }
    }

    Future<void> use(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(const Key('idp-scan-use')));
      await tester.tap(find.byKey(const Key('idp-scan-use')));
      await tester.pumpAndSettle();
    }

    testWidgets('PAN: one photo, then the check, then the number is kept', (
      tester,
    ) async {
      var reads = 0;
      AadhaarDetails? got;
      final c = await _pump(
        tester,
        readCard: () async {
          reads++;
          return 'INCOME TAX DEPARTMENT\nABCDE1234F\nName\nRAMESH KUMAR\n'
              "Father's Name\nSURESH KUMAR\nDate of Birth\n12/05/1990";
        },
        onScanned: (d) => got = d,
      );
      await scan(tester, 'PAN', photos: 1);
      // A PAN has only a front: no question about the back.
      expect(find.text('Now the BACK of the card'), findsNothing);
      expect(reads, 1);
      expect(find.byKey(const Key('idp-scan-gender')), findsNothing);
      await use(tester);
      expect(c.text, 'PAN ABCDE1234F');
      expect(got!.type, 'PAN');
      expect(got!.name, 'Ramesh Kumar');
      expect(got!.relative, 'Suresh Kumar');
      expect(got!.toText(), contains('PAN number: ABCDE1234F'));
    });

    testWidgets('driving licence: front, back, and its own number', (
      tester,
    ) async {
      var reads = 0;
      AadhaarDetails? got;
      final c = await _pump(
        tester,
        readCard: () async => reads++ == 0
            ? 'Driving Licence\nDL No: TN01 20110012345\nName: RAMESH KUMAR\n'
                  'DOB: 12-05-1990'
            : 'Address: 12, ANNA STREET, MADURAI - 625001',
        onScanned: (d) => got = d,
      );
      await scan(tester, 'Driving License');
      await use(tester);
      expect(c.text, 'Driving License TN0120110012345');
      expect(got!.type, 'Driving License');
      expect(got!.address, contains('MADURAI'));
      expect(got!.toText(), contains('Driving licence number'));
    });

    testWidgets('voter ID: the card asks for its own front', (tester) async {
      await _pump(
        tester,
        readCard: () async => 'ABC1234567\nElector\'s Name : Ramesh Kumar',
        onScanned: (_) {},
      );
      await _type(tester, 'Voter ID');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('idp-scan')));
      await tester.pumpAndSettle();
      expect(
        find.text('Photograph the FRONT of the Voter ID card'),
        findsOneWidget,
      );
    });

    testWidgets('Other has no camera button', (tester) async {
      await _pump(tester, readCard: () async => '', onScanned: (_) {});
      await _type(tester, 'Other');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('idp-scan')), findsNothing);
    });

    testWidgets('a PAN photo with no PAN in it says so and keeps nothing', (
      tester,
    ) async {
      AadhaarDetails? got;
      final c = await _pump(
        tester,
        readCard: () async => '~~ ##',
        onScanned: (d) => got = d,
      );
      await scan(tester, 'PAN', photos: 1);
      expect(find.textContaining('Nothing could be read'), findsOneWidget);
      expect(got, isNull);
      expect(c.text, 'PAN');
    });
  });
  group('the check after a scan cannot be closed by accident', () {
    Future<TextEditingController> scanned(
      WidgetTester tester,
      void Function(AadhaarDetails) onScanned,
    ) async {
      var reads = 0;
      final c = await _pump(
        tester,
        readCard: () async => reads++ == 0 ? _front : _back,
        onScanned: onScanned,
        savedTo: 'Saved on the seller record',
      );
      await _type(tester, 'Aadhaar');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('idp-scan')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('idp-scan-go')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('idp-scan-go')));
      await tester.pumpAndSettle();
      return c;
    }

    testWidgets('it says where the details are saved, with the pincode', (
      tester,
    ) async {
      await scanned(tester, (_) {});
      // Behind the (i): no note on the page (owner, 2026-12-29).
      expect(find.textContaining('Saved on the seller record'), findsNothing);
      await tester.tap(find.byKey(const Key('idp-scan-help')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Saved on the seller record'), findsOneWidget);
      await tester.tap(find.byKey(const Key('idp-scan-help')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('idp-scan-pincode')))
            .controller!
            .text,
        '638003',
      );
      // The whole number, as read.
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('idp-scan-number')))
            .controller!
            .text,
        '123456789012',
      );
    });

    testWidgets('a tap outside does not close it', (tester) async {
      await scanned(tester, (_) {});
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('idp-scan-use')), findsOneWidget);
    });

    testWidgets('Back asks first; "Keep editing" keeps what was typed', (
      tester,
    ) async {
      await scanned(tester, (_) {});
      await tester.enterText(find.byKey(const Key('idp-scan-name')), 'R K');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard the scanned details?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm-no')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('idp-scan-name')))
            .controller!
            .text,
        'R K',
      );
    });

    testWidgets('Cancel, then Discard, keeps nothing', (tester) async {
      AadhaarDetails? got;
      final c = await scanned(tester, (d) => got = d);
      await tester.ensureVisible(find.byKey(const Key('idp-scan-cancel')));
      await tester.tap(find.byKey(const Key('idp-scan-cancel')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('idp-scan-discard')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('idp-scan-use')), findsNothing);
      expect(got, isNull);
      expect(c.text, 'Aadhaar');
    });
  });
}
