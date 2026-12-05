import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/printing/pdf_preview.dart';

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

Future<void> open(WidgetTester tester, Future<Uint8List> Function() pdf) async {
  tester.view.physicalSize = const Size(540, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            key: const Key('open'),
            onPressed: () =>
                showPdfPreview(context, title: 'Sample bill', pdf: pdf()),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open')));
  await tester.pumpAndSettle();
}

double scaleOf(WidgetTester tester) => tester
    .widget<InteractiveViewer>(find.byKey(const Key('preview-viewer')))
    .transformationController!
    .value
    .getMaxScaleOnAxis();

void main() {
  testWidgets('the paper opens full screen and zooms in, out and back', (
    tester,
  ) async {
    pdfPagesOf = (_, _) async => [_png];
    await open(tester, () => Future.value(Uint8List(10)));
    expect(find.text('Sample bill'), findsOneWidget);
    expect(scaleOf(tester), 1);

    await tester.tap(find.byKey(const Key('preview-zoom-in')));
    await tester.pump();
    expect(scaleOf(tester), closeTo(1.5, 0.01));
    await tester.tap(find.byKey(const Key('preview-zoom-in')));
    await tester.pump();
    expect(scaleOf(tester), closeTo(2.25, 0.01));

    await tester.tap(find.byKey(const Key('preview-zoom-out')));
    await tester.pump();
    expect(scaleOf(tester), closeTo(1.5, 0.01));

    await tester.tap(find.byKey(const Key('preview-zoom-in')));
    await tester.tap(find.byKey(const Key('preview-fit')));
    await tester.pump();
    expect(scaleOf(tester), 1);
  });

  testWidgets('zoom stops at the largest size and never goes below fit', (
    tester,
  ) async {
    pdfPagesOf = (_, _) async => [_png];
    await open(tester, () => Future.value(Uint8List(10)));
    for (var i = 0; i < 12; i++) {
      await tester.tap(find.byKey(const Key('preview-zoom-in')));
      await tester.pump();
    }
    expect(scaleOf(tester), 6);
    for (var i = 0; i < 12; i++) {
      await tester.tap(find.byKey(const Key('preview-zoom-out')));
      await tester.pump();
    }
    expect(scaleOf(tester), 1);
  });

  testWidgets('a double tap zooms in, and another one goes back', (
    tester,
  ) async {
    pdfPagesOf = (_, _) async => [_png];
    await open(tester, () => Future.value(Uint8List(10)));
    final at = tester.getCenter(find.byKey(const Key('preview-viewer')));
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(at);
    await tester.pumpAndSettle();
    expect(scaleOf(tester), closeTo(2.5, 0.01));
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(at);
    await tester.pumpAndSettle();
    expect(scaleOf(tester), 1);
  });

  testWidgets('every page of a long paper is shown', (tester) async {
    pdfPagesOf = (_, _) async => [_png, _png, _png];
    await open(tester, () => Future.value(Uint8List(10)));
    expect(find.text('Page 1 of 3'), findsOneWidget);
    expect(find.text('Page 3 of 3'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(3));
  });

  testWidgets('when the phone cannot draw it, it says so and can be closed', (
    tester,
  ) async {
    pdfPagesOf = (_, _) async => throw Exception('no drawing here');
    await open(tester, () => Future.value(Uint8List(10)));
    expect(find.byKey(const Key('preview-unavailable')), findsOneWidget);
    await tester.tap(find.byKey(const Key('preview-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('open')), findsOneWidget);
  });

  testWidgets('a paper that failed to build says so, not a blank page', (
    tester,
  ) async {
    pdfPagesOf = (_, _) async => [_png];
    await open(tester, () => Future<Uint8List>.error(StateError('bad')));
    expect(find.byKey(const Key('preview-unavailable')), findsOneWidget);
  });
}
