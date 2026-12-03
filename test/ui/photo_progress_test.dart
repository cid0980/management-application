// A PHOTO SHOWS WHERE IT IS: three real steps, and the ring fills across
// them, so the upload never looks like "0, then suddenly done".
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/photo_uploader.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/photo_progress.dart';
import 'package:fm_shop/ui/widgets/photo_strip.dart';
import 'package:provider/provider.dart';

class _Slow implements PhotoUploader {
  final upload = Completer<String?>();
  late PhotoProgress report;
  @override
  bool get isConfigured => true;
  @override
  Future<String?> pickAndUpload({
    required bool camera,
    PhotoProgress? onProgress,
  }) {
    report = onProgress!;
    onProgress(PhotoStage.shrinking, null);
    return upload.future;
  }
}

void main() {
  test('the ring only ever moves forward through the three steps', () {
    final values = [
      photoOverall(PhotoStage.shrinking, null)!,
      photoOverall(PhotoStage.uploading, 0)!,
      photoOverall(PhotoStage.uploading, 0.5)!,
      photoOverall(PhotoStage.uploading, 1)!,
      photoOverall(PhotoStage.saving, null)!,
    ];
    for (var i = 1; i < values.length; i++) {
      expect(values[i], greaterThan(values[i - 1]));
    }
    expect(values.last, lessThan(1));
  });

  testWidgets('smaller, then uploading with its percent, then adding it to '
      'the record: each said with its step', (tester) async {
    tester.view.physicalSize = const Size(540, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final uploader = _Slow();
    final added = Completer<void>();
    await tester.pumpWidget(
      Provider<PhotoUploader>.value(
        value: uploader,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PhotoStrip(photos: const [], onAdd: (_) => added.future),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('photo-empty-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photo-take')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Making it smaller…'), findsOneWidget);
    expect(find.text('8%'), findsOneWidget);
    expect(find.textContaining('/3'), findsNothing);

    uploader.report(PhotoStage.uploading, 0.45);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Uploading…'), findsOneWidget);
    expect(find.text('47%'), findsOneWidget);

    uploader.upload.complete('fs://shops/s/photos/202612/1.jpg');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Adding it to the record…'), findsOneWidget);
    expect(find.text('92%'), findsOneWidget);

    added.complete();
    await tester.pumpAndSettle();
    expect(find.text('Adding it to the record…'), findsNothing);
  });
}
