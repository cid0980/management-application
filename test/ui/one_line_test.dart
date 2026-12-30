import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:fm_shop/ui/theme/one_line.dart';
import 'package:fm_shop/ui/widgets/input_sheet.dart';

/// The owner's rules of 30 Dec 2026: the words on a button are one line,
/// always; a small form that starts with a text box opens with the keyboard.
void main() {
  Future<void> show(WidgetTester t, Widget child) => t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('long words on a narrow button: one line, drawn smaller', (
    t,
  ) async {
    var taps = 0;
    await show(
      t,
      SizedBox(
        width: 150,
        child: OutlinedButton.icon(
          onPressed: () => taps++,
          icon: const Icon(Icons.person),
          label: const Text('Delete my account for ever'),
        ),
      ),
    );
    final box = t.renderObject<RenderOneLine>(find.byType(OneLine));
    expect(box.scale, lessThan(1));
    final words = t.getRect(find.byType(Text));
    final button = t.getRect(find.byType(OutlinedButton));
    expect(words.height, lessThan(24));
    expect(words.right, lessThanOrEqualTo(button.right));
    expect(words.left, greaterThanOrEqualTo(button.left));
    await t.tap(find.byType(OutlinedButton));
    expect(taps, 1);
  });

  testWidgets('words that fit are drawn at their own size', (t) async {
    await show(t, FilledButton(onPressed: () {}, child: const Text('Save')));
    expect(t.renderObject<RenderOneLine>(find.byType(OneLine)).scale, 1);
  });

  Future<bool> keyboardFor(WidgetTester t, List<Widget> content) async {
    await show(
      t,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showInputSheet<void>(
            context: context,
            builder: (_) => InputSheet(
              title: const Text('Small form'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: content,
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    return t.testTextInput.isVisible;
  }

  testWidgets('a small form that starts with a text box opens the keyboard', (
    t,
  ) async {
    expect(
      await keyboardFor(t, [
        const TextField(),
        OutlinedButton(onPressed: () {}, child: const Text('Pick')),
      ]),
      isTrue,
    );
  });

  testWidgets('one that starts with something to tap waits', (t) async {
    expect(
      await keyboardFor(t, [
        OutlinedButton(onPressed: () {}, child: const Text('Pick')),
        const TextField(),
      ]),
      isFalse,
    );
  });
}
