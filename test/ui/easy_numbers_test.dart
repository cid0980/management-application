import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:fm_shop/ui/widgets/big_box.dart';
import 'package:fm_shop/ui/widgets/easy_numbers.dart';
import 'package:fm_shop/ui/widgets/shake.dart';

void main() {
  test('commas the Indian way, on what is typed so far', () {
    expect(withCommas(''), '');
    expect(withCommas('500'), '500');
    expect(withCommas('1500'), '1,500');
    expect(withCommas('12000'), '12,000');
    expect(withCommas('125000'), '1,25,000');
    expect(withCommas('99999999'), '9,99,99,999');
    expect(withCommas('1500.'), '1,500.');
    expect(withCommas('1,2500.50'), '12,500.50');
    expect(withCommas('about 500'), 'about 500');
  });

  group('typing an amount', () {
    TextEditingValue at(String text, int cursor) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
    TextEditingValue edit(TextEditingValue was, TextEditingValue now) =>
        commaMoneyInput().single.formatEditUpdate(was, now);

    test('the commas come by themselves', () {
      expect(edit(at('1,250', 5), at('1,2500', 6)), at('12,500', 6));
    });

    test('a digit put in the middle keeps the cursor after it', () {
      expect(edit(at('12,000', 1), at('192,000', 2)), at('1,92,000', 3));
    });

    test('deleting a comma deletes the digit before it', () {
      expect(edit(at('12,000', 3), at('12000', 2)), at('1,000', 1));
    });

    test('what the money rule refuses is still refused', () {
      final was = at('9,99,99,999', 11);
      expect(edit(was, at('9,99,99,9991', 12)), was);
      expect(edit(at('1.50', 4), at('1.505', 5)), at('1.50', 4));
    });
  });

  test('an amount put in by the app has its commas', () {
    final box = MoneyBoxController(text: '4000');
    expect(box.text, '4,000');
    box.text = '125000';
    expect(box.text, '1,25,000');
    expect(box.plain, '125000');
    box.dispose();
  });

  testWidgets('an IMEI is only drawn in groups', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    final box = GroupedDigitsController.imei()..text = '354879104523681';
    addTearDown(box.dispose);
    final drawn = box.buildTextSpan(context: context, withComposing: false);
    // The same letters in the same places, so the cursor is right.
    expect(drawn.toPlainText(), '354879104523681');
    final gaps = [
      for (final s in drawn.children!.cast<TextSpan>())
        if (s.style?.letterSpacing != null) s.text,
    ];
    expect(gaps, ['5', '0', '8']);
    expect(box.text, '354879104523681');
  });

  testWidgets('a long amount is drawn smaller, never under 16', (tester) async {
    final box = MoneyBoxController();
    addTearDown(box.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: GreenWhiteForm(
          calm: true,
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 220,
                child: BigBox(
                  controller: box,
                  child: TextField(controller: box),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    double size() =>
        tester.widget<EditableText>(find.byType(EditableText)).style.fontSize!;
    final still = size();
    await tester.showKeyboard(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(size(), 24);
    box.text = '99999999';
    await tester.pumpAndSettle();
    expect(size(), inInclusiveRange(16, 23));
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(size(), still);
  });

  // Owner, 2026-12-30: "for all fields in forms".
  testWidgets('the box typed in is bigger in every form, on the app\'s own '
      'theme too', (tester) async {
    final box = TextEditingController();
    addTearDown(box.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: BigBox(
            controller: box,
            child: TextField(controller: box),
          ),
        ),
      ),
    );
    final before = tester.getSize(find.byType(TextField)).height;
    await tester.showKeyboard(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(TextField)).height,
      greaterThan(before + 10),
    );
  });

  testWidgets('a wrong amount shakes at every refused try, not while it is '
      'typed', (tester) async {
    Future<void> show(int tries, {required bool wrong}) => tester.pumpWidget(
      MaterialApp(
        home: Shake(
          tries: tries,
          wrong: wrong,
          child: const SizedBox(key: Key('box')),
        ),
      ),
    );
    double x() => tester.getTopLeft(find.byKey(const Key('box'))).dx;
    await show(0, wrong: false);
    final still = x();
    Future<bool> moves() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      final moved = x() != still;
      await tester.pumpAndSettle();
      expect(x(), closeTo(still, 0.01));
      return moved;
    }

    await show(1, wrong: true);
    expect(await moves(), isTrue);
    await show(2, wrong: true);
    expect(await moves(), isTrue);
    // Put right, then wrong again while typing: no new try.
    await show(2, wrong: false);
    await show(2, wrong: true);
    expect(await moves(), isFalse);
    // Refused for another box.
    await show(2, wrong: false);
    await show(3, wrong: false);
    expect(await moves(), isFalse);
  });
}
