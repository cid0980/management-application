import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/shell/system_bars.dart';

void main() {
  testWidgets('a white page after Home has a dark clock; Home keeps a light '
      'one', (tester) async {
    Future<void> show(Widget page) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, child) => SystemBars(child: child!),
          home: page,
        ),
      );
      await tester.pumpAndSettle();
    }

    tester.view.padding = const FakeViewPadding(top: 90);
    addTearDown(tester.view.reset);

    await show(
      const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(key: Key('home')),
      ),
    );
    expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.light);
    await show(const Scaffold(key: Key('repairs')));
    expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.dark);
  });
}
