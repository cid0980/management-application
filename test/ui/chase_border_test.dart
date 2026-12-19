import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/widgets/chase_border.dart';

/// The green light that runs round Home's "Get your shop ready" box.
void main() {
  Future<void> pump(
    WidgetTester tester, {
    bool noMotion = false,
    VoidCallback? onTap,
  }) => tester.pumpWidget(
    MaterialApp(
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: noMotion),
        child: page!,
      ),
      home: Center(
        child: ChaseBorder(
          child: GestureDetector(
            onTap: onTap,
            child: Container(width: 200, height: 100, color: Colors.white),
          ),
        ),
      ),
    ),
  );

  testWidgets('keeps going round, and taps reach the box under it', (
    tester,
  ) async {
    ChaseBorder.loops = true;
    var taps = 0;
    await pump(tester, onTap: () => taps++);
    await tester.pump(const Duration(seconds: 9));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.tap(find.byType(Container));
    expect(taps, 1);
    expect(tester.getSize(find.byType(ChaseBorder)), const Size(200, 100));
  });

  testWidgets('a phone set to no motion gets no light', (tester) async {
    ChaseBorder.loops = true;
    await pump(tester, noMotion: true);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isFalse);
  });
}
