// SEVERAL PHOTOS AT ONCE ON THE PURCHASE FORM (owner: "Upload multiple pic
// at once should be available in pics fields"). Chosen from the gallery at
// an empty place, they fill that place and the empty ones after it, in
// order; the seller's live photo is never filled from the gallery, and
// "Retake" is still one photo.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:fm_shop/data/photo_uploader.dart';
import 'package:fm_shop/data/shop_photos.dart';

import 'purchase_form_test.dart' as pf;

/// Hands back as many photos as asked for, up to [have], at once.
class _Gallery implements PhotoUploader {
  @override
  bool get shootsInARow => false;

  @override
  Future<String?> uploadTaken(XFile file, {PhotoProgress? onProgress}) async =>
      null;
  _Gallery(this.have);
  final int have;
  final limits = <int>[];
  var _n = 0;

  String _next() {
    final url = 'fs://shops/s/photos/202612/${++_n}.jpg';
    // Already on the phone, so the tile shows it without a download.
    PhotoBytes.instance.remember(
      url,
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
      ),
    );
    return url;
  }

  @override
  bool get isConfigured => true;

  @override
  Future<String?> pickAndUpload({
    required bool camera,
    PhotoProgress? onProgress,
  }) async => _next();

  @override
  Future<int> pickManyAndUpload({
    required int limit,
    required Future<void> Function(String url) onEach,
    PhotoProgress? onProgress,
    PhotoCount? onCount,
  }) async {
    limits.add(limit);
    final count = have < limit ? have : limit;
    for (var i = 1; i <= count; i++) {
      onCount?.call(i, count);
      await onEach(_next());
    }
    return count;
  }
}

bool filled(String key) => find.byKey(Key('$key-remove')).evaluate().isNotEmpty;

void main() {
  testWidgets('three chosen at the front view fill front, back and left', (
    tester,
  ) async {
    final gallery = _Gallery(3);
    await pf.pumpForm(tester, photos: gallery);
    await pf.tapKey(tester, 'photo-front');
    expect(find.text('Choose photos from gallery (up to 6)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('photo-choose')));
    await tester.pumpAndSettle();
    expect(gallery.limits, [6]);
    expect(filled('photo-front'), isTrue);
    expect(filled('photo-back'), isTrue);
    expect(filled('photo-left'), isTrue);
    expect(filled('photo-right'), isFalse);
    expect(find.text('3 photos saved'), findsOneWidget);

    // Retake is one photo: the gallery offers one, not several.
    await tester.tap(find.byKey(const Key('photo-back-retake')));
    await tester.pumpAndSettle();
    // The next photo's card has the same words; this is the sheet's button.
    expect(
      find.descendant(
        of: find.byKey(const Key('photo-choose')),
        matching: find.text('Choose from gallery'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('up to'), findsNothing);
  });

  testWidgets('the ID card front and back come from the gallery together, '
      'with up to two more IDs after them; the live photo of the seller is '
      'left for the camera', (tester) async {
    final gallery = _Gallery(5);
    await pf.pumpForm(tester, photos: gallery);
    // The ID part shows once the seller is chosen (owner, 2026-12-21).
    await pf.pickSeller(tester, 'rames', 'c-ramesh');
    await pf.tapKey(tester, 'step1-idcard-front');
    // Front, back and the two extra IDs (kMaxExtraIds).
    expect(find.text('Choose photos from gallery (up to 4)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('photo-choose')));
    await tester.pumpAndSettle();
    expect(gallery.limits, [4]);
    expect(filled('step1-idcard-front'), isTrue);
    expect(filled('step1-idcard-back'), isTrue);
    expect(filled('step1-idcard-face'), isFalse);

    // The live photo goes straight to the camera: no gallery choice.
    await tester.tap(find.byKey(const Key('step1-idcard-face')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('photo-choose')), findsNothing);
    expect(filled('step1-idcard-face'), isTrue);
  });
}
