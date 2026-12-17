// A PHOTO SHOWS WHERE IT IS: three real steps, and the ring fills across
// them, so the upload never looks like "0, then suddenly done".
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:fm_shop/data/photo_uploader.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/photo_progress.dart';
import 'package:fm_shop/ui/widgets/photo_strip.dart';
import 'package:provider/provider.dart';

class _Slow implements PhotoUploader {
  @override
  bool get shootsInARow => false;

  @override
  Future<String?> uploadTaken(XFile file, {PhotoProgress? onProgress}) async =>
      null;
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

  @override
  Future<int> pickManyAndUpload({
    required int limit,
    required Future<void> Function(String url) onEach,
    PhotoProgress? onProgress,
    PhotoCount? onCount,
  }) async => 0;
}

/// Hands back [count] photos chosen at once; [failAt] (from 1) fails.
class _Batch implements PhotoUploader {
  @override
  bool get shootsInARow => false;

  @override
  Future<String?> uploadTaken(XFile file, {PhotoProgress? onProgress}) async =>
      null;
  _Batch(this.count, {this.failAt});
  final int count;
  final int? failAt;
  int? askedLimit;
  final step = <Completer<void>>[];
  @override
  bool get isConfigured => true;
  @override
  Future<String?> pickAndUpload({
    required bool camera,
    PhotoProgress? onProgress,
  }) async => null;
  @override
  Future<int> pickManyAndUpload({
    required int limit,
    required Future<void> Function(String url) onEach,
    PhotoProgress? onProgress,
    PhotoCount? onCount,
  }) async {
    askedLimit = limit;
    for (var i = 1; i <= count; i++) {
      onCount?.call(i, count);
      onProgress?.call(PhotoStage.uploading, 0.5);
      final c = Completer<void>();
      step.add(c);
      await c.future;
      if (i == failAt) throw const PhotoUploadError('No internet.');
      await onEach('fs://shops/s/photos/202612/$i.jpg');
    }
    return count;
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

  testWidgets('photos sit two to a row, and Remove takes off the right one', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    const urls = [
      'fs://shops/s/photos/202612/1.jpg',
      'fs://shops/s/photos/202612/2.jpg',
      'fs://shops/s/photos/202612/3.jpg',
    ];
    final removed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PhotoStrip(
            photos: urls,
            onAdd: (_) async {},
            onRemove: removed.add,
          ),
        ),
      ),
    );
    Rect at(String k) => tester.getRect(find.byKey(Key(k)));
    expect(at('photo-0').top, at('photo-1').top);
    expect(at('photo-2').top, greaterThan(at('photo-0').bottom));
    // Three taken, one place left.
    expect(at('photo-empty-0').top, at('photo-2').top);
    expect(find.byKey(const Key('photo-empty-1')), findsNothing);
    await tester.tap(find.byKey(const Key('photo-1-remove')));
    expect(removed, [urls[1]]);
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

  testWidgets('no byte count from the upload: the ring keeps moving, '
      'never past the step, never backwards (owner: stuck at 20%, then done)', (
    tester,
  ) async {
    int percent() {
      final t = tester.widget<Text>(find.byKey(const Key('photo-percent')));
      return int.parse(t.data!.replaceAll('%', ''));
    }

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: PhotoProgressBody(stage: PhotoStage.uploading)),
      ),
    );
    await tester.pump();
    final first = percent();
    expect(first, 20);
    var last = first;
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 2));
      final now = percent();
      expect(now, greaterThanOrEqualTo(last));
      last = now;
    }
    expect(last, greaterThan(40));
    // Still below where "Adding it to the record" starts.
    expect(last, lessThanOrEqualTo(78));
    await tester.pumpAndSettle();
    expect(percent(), lessThanOrEqualTo(78));
  });

  Future<void> openGallery(
    WidgetTester tester,
    PhotoUploader uploader,
    List<String> added,
  ) async {
    tester.view.physicalSize = const Size(540, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Provider<PhotoUploader>.value(
        value: uploader,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PhotoStrip(
              photos: const [],
              onAdd: (u) async => added.add(u),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('photo-empty-0')));
    await tester.pumpAndSettle();
    expect(find.text('Choose photos from gallery (up to 10)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('photo-choose')));
    await tester.pump();
  }

  testWidgets('several photos chosen at once go up one after another, '
      'each saved as it lands (owner: upload many at once)', (tester) async {
    final uploader = _Batch(3);
    final added = <String>[];
    await openGallery(tester, uploader, added);
    expect(uploader.askedLimit, kMaxPhotosAtOnce);
    expect(find.text('1 of 3'), findsOneWidget);
    uploader.step[0].complete();
    await tester.pump();
    await tester.pump();
    expect(added, hasLength(1));
    expect(find.text('2 of 3'), findsOneWidget);
    uploader.step[1].complete();
    await tester.pump();
    await tester.pump();
    uploader.step[2].complete();
    await tester.pumpAndSettle();
    expect(added, [
      'fs://shops/s/photos/202612/1.jpg',
      'fs://shops/s/photos/202612/2.jpg',
      'fs://shops/s/photos/202612/3.jpg',
    ]);
    expect(find.text('3 photos saved'), findsOneWidget);
    expect(find.byKey(const Key('photo-batch')), findsNothing);
  });

  testWidgets('one of a batch fails: the ones already up are kept and it '
      'says how many were saved', (tester) async {
    final uploader = _Batch(3, failAt: 2);
    final added = <String>[];
    await openGallery(tester, uploader, added);
    uploader.step[0].complete();
    await tester.pump();
    await tester.pump();
    uploader.step[1].complete();
    await tester.pumpAndSettle();
    expect(added, ['fs://shops/s/photos/202612/1.jpg']);
    expect(find.textContaining('1 of 3 photos saved.'), findsOneWidget);
    expect(find.byKey(const Key('photo-batch')), findsNothing);
  });

  testWidgets('with animations off it shows only what is known', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: PhotoProgressBody(stage: PhotoStage.uploading)),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('20%'), findsOneWidget);
  });
}
