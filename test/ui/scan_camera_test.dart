import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/barcode_scan.dart';
import 'package:fm_shop/ui/widgets/imei_scan.dart';
import 'package:fm_shop/ui/widgets/scan_camera.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// A camera that starts, zooms, lights its torch and sees what it is told.
class _FakeCamera extends MobileScannerPlatform {
  final codes = StreamController<BarcodeCapture?>.broadcast();
  final torch = StreamController<TorchState>.broadcast();
  double zoom = 0;

  void sees(String code) =>
      codes.add(BarcodeCapture(barcodes: [Barcode(rawValue: code)]));

  @override
  Stream<BarcodeCapture?> get barcodesStream => codes.stream;
  @override
  Stream<TorchState> get torchStateStream => torch.stream;
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Widget buildCameraView() => const SizedBox.expand();
  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async =>
      const MobileScannerViewAttributes(
        cameraDirection: CameraFacing.back,
        currentTorchMode: TorchState.off,
        size: Size(720, 1280),
      );
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<void> setZoomScale(double zoomScale) async => zoom = zoomScale;
  @override
  Future<void> toggleTorch() async => torch.add(TorchState.on);
}

/// The full-screen camera every scan button opens: with a camera that works,
/// and without one, when closing and typing still have to.
void main() {
  Future<void> open(
    WidgetTester tester,
    Future<void> Function(BuildContext) scan, {
    Locale locale = const Locale('en'),
    Size size = const Size(360, 640),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => scan(context),
            child: const Text('scan'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('scan'));
    await tester.pumpAndSettle();
  }

  group('with a camera', () {
    late _FakeCamera camera;
    setUp(() {
      final real = MobileScannerPlatform.instance;
      MobileScannerPlatform.instance = camera = _FakeCamera();
      addTearDown(() => MobileScannerPlatform.instance = real);
    });

    testWidgets('it opens, zooms, lights up, and one code closes it', (
      tester,
    ) async {
      String? got;
      await open(tester, (c) async => got = await scanOneBarcode(c));
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('scan-zoom-2×')));
      await tester.pumpAndSettle();
      expect(camera.zoom, greaterThan(0));
      await tester.tap(find.byKey(const Key('scan-zoom-1×')));
      await tester.pumpAndSettle();
      expect(camera.zoom, 0);

      final dark = tester.widget<Icon>(
        find.descendant(
          of: find.byKey(const Key('scan-torch')),
          matching: find.byType(Icon),
        ),
      );
      await tester.tap(find.byKey(const Key('scan-torch')));
      await tester.pumpAndSettle();
      final lit = tester.widget<Icon>(
        find.descendant(
          of: find.byKey(const Key('scan-torch')),
          matching: find.byType(Icon),
        ),
      );
      expect(lit.icon, isNot(dark.icon));

      camera.sees('https://example.com/scan/26001');
      await tester.pumpAndSettle();
      expect(got, '26001');
      expect(find.text('scan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the IMEI scan stays open for the second number', (
      tester,
    ) async {
      (String, String?)? got;
      await open(tester, (c) async => got = await scanImeiPair(c));
      expect(tester.takeException(), isNull);
      camera.sees('354879104523681');
      await tester.pumpAndSettle();
      expect(find.text('354879104523681'), findsOneWidget);
      // Said on the picture; where to point it is behind the (i).
      expect(find.text('IMEI 1 read. Now scan IMEI 2'), findsOneWidget);
      expect(find.byType(CameraHelp), findsOneWidget);
      expect(got, isNull);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(got, ('354879104523681', null));
    });
  });

  testWidgets('a number typed under the picture comes back', (tester) async {
    String? got;
    await open(tester, (c) async => got = await scanOneBarcode(c));
    expect(find.byKey(const Key('scan-photos')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('scan-type')), '26001');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('scan-type-go')));
    await tester.pumpAndSettle();
    expect(got, '26001');
    expect(find.text('scan'), findsOneWidget);
  });

  testWidgets('closed: nothing comes back', (tester) async {
    var closed = false;
    String? got = 'x';
    await open(tester, (c) async {
      got = await scanOneBarcode(c);
      closed = true;
    });
    await tester.tap(find.byKey(const Key('scan-close')));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
    expect(got, isNull);
  });

  for (final lang in ['en', 'ta', 'hi']) {
    testWidgets('$lang: the typing box stays above the keyboard', (
      tester,
    ) async {
      await open(tester, scanOneBarcode, locale: Locale(lang));
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      final box = tester.getRect(find.byKey(const Key('scan-type')));
      expect(box.bottom, lessThanOrEqualTo(640 - 280));
      expect(tester.takeException(), isNull);
    });

    testWidgets('$lang: the IMEI scan keeps its two boxes', (tester) async {
      await open(tester, scanImeiPair, locale: Locale(lang));
      expect(find.byKey(const Key('imei-slot-1')), findsOneWidget);
      expect(find.byKey(const Key('imei-slot-2')), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.byKey(const Key('scan-type')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the serial scan opens full screen and closes', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SerialScanButton(onScanned: (_) {})),
      ),
    );
    await tester.tap(find.byKey(const Key('serial-scan')));
    await tester.pumpAndSettle();
    expect(find.byType(FilledButton), findsOneWidget);
    await tester.tap(find.byKey(const Key('scan-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('serial-scan')), findsOneWidget);
  });
}
