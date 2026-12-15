import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fm_shop/ui/widgets/input_rules.dart';
import 'package:fm_shop/ui/widgets/next_when_full.dart';

void main() {
  late TextEditingController number;
  late FocusNode here;
  late FocusNode next;

  Future<void> pump(
    WidgetTester tester, {
    int? digits = kPhoneDigits,
    String start = '',
    bool Function()? stay,
  }) async {
    number = TextEditingController(text: start);
    here = FocusNode();
    next = FocusNode();
    addTearDown(number.dispose);
    addTearDown(here.dispose);
    addTearDown(next.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              NextWhenFull(
                digits: digits,
                controller: number,
                stay: stay,
                child: TextField(
                  key: const Key('number'),
                  controller: number,
                  focusNode: here,
                  decoration: InputDecoration(
                    suffixIcon: IconButton(
                      icon: const Text('i'),
                      onPressed: () {},
                    ),
                  ),
                ),
              ),
              // Opens a calendar: not a box to type in.
              const TextField(readOnly: true),
              TextField(focusNode: next),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> type(WidgetTester tester, String text, {int? cursor}) async {
    here.requestFocus();
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: cursor ?? text.length),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the last digit goes on to the next box to type in', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, '987654321');
    expect(here.hasFocus, isTrue);
    await type(tester, '9876543210');
    expect(next.hasFocus, isTrue);
  });

  testWidgets('coming back to put a digit right stays in the box', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, '9876543210');
    expect(next.hasFocus, isTrue);
    // The last digit, then one in the middle.
    await type(tester, '987654321');
    await type(tester, '9876543215');
    expect(here.hasFocus, isTrue);
    await type(tester, '986543215', cursor: 2);
    await type(tester, '9886543215', cursor: 3);
    expect(here.hasFocus, isTrue);
  });

  testWidgets('a box emptied and filled again goes on again', (tester) async {
    await pump(tester, start: '9876543210');
    await type(tester, '');
    await type(tester, '9123456780');
    expect(next.hasFocus, isTrue);
  });

  testWidgets('a number put in by a scan moves nothing', (tester) async {
    await pump(tester);
    here.requestFocus();
    await tester.pump();
    number.text = '9876543210';
    await tester.pumpAndSettle();
    expect(here.hasFocus, isTrue);
  });

  testWidgets('an IMEI that does not add up stays by its warning', (
    tester,
  ) async {
    await pump(tester, digits: kImeiDigits);
    await type(tester, '490154203237519');
    expect(here.hasFocus, isTrue);
    await type(tester, '49015420323751');
    await type(tester, '490154203237518');
    expect(next.hasFocus, isTrue);
  });

  testWidgets('people listed under the box keep the cursor there', (
    tester,
  ) async {
    await pump(tester, stay: () => true);
    await type(tester, '9876543210');
    expect(here.hasFocus, isTrue);
  });

  testWidgets('a box with no fixed length never moves on', (tester) async {
    await pump(tester, digits: null);
    await type(tester, '98765432109876543210');
    expect(here.hasFocus, isTrue);
  });
}
