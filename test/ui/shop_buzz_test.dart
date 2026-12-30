import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/theme/green_wave.dart';
import 'package:fm_shop/ui/widgets/form_steps.dart';
import 'package:fm_shop/ui/widgets/shop_sound.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every button answers the finger (owner, 2026-12-29).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final buzzes = <String>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    buzzes.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            buzzes.add('${call.arguments}'.split('.').last);
          }
          return null;
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );

  Widget app({VoidCallback? onTap}) => MaterialApp(
    theme: ThemeData(splashFactory: const GreenWave()),
    navigatorObservers: [PageBuzz()],
    home: Builder(
      builder: (context) => Scaffold(
        body: ListView(
          children: [
            FilledButton(onPressed: onTap ?? () {}, child: const Text('Save')),
            const FilledButton(onPressed: null, child: Text('Off')),
            InkWell(onTap: () {}, child: const Text('Row')),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const Text('Two')),
              ),
              child: const Text('Open'),
            ),
            TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => const Text('Form'),
              ),
              child: const Text('Sheet'),
            ),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    ),
  );

  testWidgets('a tap is one light buzz, on a button and on a row', (t) async {
    await t.pumpWidget(app());
    expect(buzzes, isEmpty, reason: 'the app opening is not a tap');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(buzzes, ['lightImpact']);
    await t.tap(find.text('Row'));
    await t.pumpAndSettle();
    expect(buzzes, ['lightImpact', 'lightImpact']);
  });

  testWidgets('a greyed button and a scroll do not buzz', (t) async {
    await t.pumpWidget(app());
    await t.tap(find.text('Off'));
    await t.drag(find.text('Save'), const Offset(0, -200));
    await t.pumpAndSettle();
    expect(buzzes, isEmpty);
  });

  testWidgets('the next page or form is a firmer buzz', (t) async {
    await t.pumpWidget(app());
    await t.tap(find.text('Sheet'));
    await t.pumpAndSettle();
    expect(buzzes, ['lightImpact', 'mediumImpact']);
    Navigator.of(t.element(find.text('Form'))).pop();
    await t.pumpAndSettle();
    buzzes.clear();
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(buzzes, ['lightImpact', 'mediumImpact']);
  });

  testWidgets('so is the next step of a form', (t) async {
    Widget bar(int step) => MaterialApp(
      home: Scaffold(
        body: FormStepBar(step: step, labels: const ['A', 'B'], onTap: (_) {}),
      ),
    );
    await t.pumpWidget(bar(0));
    expect(buzzes, isEmpty);
    await t.pumpWidget(bar(1));
    expect(buzzes, ['mediumImpact']);
  });

  testWidgets('switched off in Settings: still, and remembered', (t) async {
    await ShopBuzz.setEnabled(false);
    await t.pumpWidget(app());
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(buzzes, isEmpty);
    ShopBuzz.enabled = true;
    await ShopBuzz.load();
    expect(ShopBuzz.enabled, isFalse);
    // Its own switch: a save still clicks.
    ShopSound.done();
    expect(buzzes, ['mediumImpact']);
  });
}
