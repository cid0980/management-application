// SEVERAL PHOTOS IN A ROW (owner, 17 Dec 2026: "i need the camera to work
// like take every pics not close for every pic ... Also skip button").
// The app's own camera stays open: it names the next shot, one round button
// takes it and moves on, Skip leaves one out, and a short moving picture
// shows what to do (turn the phone over, turn the ID card, show a side).
// Owner, 19 Dec 2026: Skip on the left, Done on the right, and photos from
// the phone's gallery wherever the camera is used.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:fm_shop/data/photo_uploader.dart';
import 'package:fm_shop/data/shop_photos.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:fm_shop/ui/widgets/photo_strip.dart';
import 'package:fm_shop/ui/widgets/scan_camera.dart';
import 'package:fm_shop/ui/widgets/shots_camera.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import 'purchase_form_test.dart' as pf;

class _FakeCamera implements ShotCamera {
  _FakeCamera({this.opens = true});
  final bool opens;
  var shots = 0;
  var stopped = false;

  @override
  Future<void> start() async {
    if (!opens) throw StateError('refused');
  }

  @override
  Widget preview() => const SizedBox.expand(key: Key('fake-preview'));

  @override
  Future<XFile> shoot() async => XFile('shot-${++shots}.jpg');

  @override
  Future<void> stop() async => stopped = true;
}

/// A camera with a torch, which says what it was told.
class _TorchCamera extends _FakeCamera implements ShotTorch {
  final torch = <bool>[];

  @override
  Future<void> setTorch(bool on) async => torch.add(on);
}

/// Sends what the open camera took; the old one-photo path also works.
class _Shop implements PhotoUploader {
  var _n = 0;
  final taken = <String>[];
  var single = 0;

  String _next() {
    final url = 'fs://shops/s/photos/202612/${++_n}.jpg';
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
  bool get shootsInARow => true;

  @override
  Future<String?> uploadTaken(XFile file, {PhotoProgress? onProgress}) async {
    taken.add(file.path);
    onProgress?.call(PhotoStage.uploading, 0.5);
    return _next();
  }

  @override
  Future<String?> pickAndUpload({
    required bool camera,
    PhotoProgress? onProgress,
  }) async {
    single++;
    return _next();
  }

  @override
  Future<int> pickManyAndUpload({
    required int limit,
    required Future<void> Function(String url) onEach,
    PhotoProgress? onProgress,
    PhotoCount? onCount,
  }) async => 0;
}

bool filled(String key) => find.byKey(Key('$key-remove')).evaluate().isNotEmpty;

/// The name of the next shot, and which one it is when they are numbered:
/// "Photo 1 of 3: Front view".
String nextLabel(WidgetTester tester) {
  final name = tester.widget<Text>(find.byKey(const Key('shots-next'))).data!;
  final count = find.byKey(const Key('shots-count'));
  return count.evaluate().isEmpty
      ? name
      : 'Photo ${tester.widget<Text>(count).data}: $name';
}

/// What to do for this shot, behind the (i).
String guideWords(WidgetTester tester) =>
    tester.widget<CameraHelp>(find.byKey(const Key('shots-guide-words'))).body;

Future<void> press(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  late _FakeCamera camera;
  final phoneGallery = pickShotsFromGallery;
  setUp(() {
    camera = _FakeCamera();
    makeShotCamera = () => camera;
  });
  tearDown(() {
    makeShotCamera = PluginShotCamera.new;
    pickShotsFromGallery = phoneGallery;
  });

  // Owner, 22 Dec 2026, on the real app: the camera's three buttons were
  // white boxes with no words. The shop's look makes such a button white,
  // and its words were white too.
  testWidgets('the words on the buttons can be read in the shop\'s look', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GreenWhiteForm(
          child: ShotsCameraPage(
            labels: const ['Front view', 'Back view'],
            onShot: (_, _) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final key in ['shots-gallery', 'shots-skip', 'shots-close']) {
      final box = tester.widget<Material>(
        find
            .descendant(
              of: find.byKey(Key(key)),
              matching: find.byType(Material),
            )
            .first,
      );
      // Black words on white, under the picture (owner, 29 Dec 2026).
      expect(box.color!.computeLuminance(), greaterThan(0.9), reason: key);
      expect(
        box.textStyle!.color!.computeLuminance(),
        lessThan(0.1),
        reason: key,
      );
    }
  });

  // Flow review G (owner, 25 Dec 2026): the photo camera gets the scan
  // camera's torch; since 29 Dec 2026 at the top, where that one has it.
  testWidgets('the torch turns on and off; a camera without one shows none', (
    tester,
  ) async {
    Future<void> pump() async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ShotsCameraPage(
            labels: const ['Front view', 'Back view'],
            onShot: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // The plain fake has no torch.
    await pump();
    expect(find.byKey(const Key('shots-torch')), findsNothing);

    final lit = _TorchCamera();
    makeShotCamera = () => lit;
    await tester.pumpWidget(const SizedBox());
    await pump();
    expect(find.byKey(const Key('shots-torch')), findsOneWidget);
    await press(tester, 'shots-torch');
    await press(tester, 'shots-torch');
    expect(lit.torch, [true, false]);
    // Taking a photo still works with it.
    await press(tester, 'shots-take');
    expect(lit.shots, 1);
  });

  group('the camera page', () {
    Future<int?> Function() open(
      WidgetTester tester,
      List<(int, String)> got, {
      List<ShotGuide>? guides,
      Set<int> liveOnly = const {},
      List<int?>? results,
    }) {
      int? result;
      var done = false;
      return () async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await openShotsCamera(
                    context,
                    labels: const ['Front view', 'Back view', 'Left side'],
                    guides: guides,
                    liveOnly: liveOnly,
                    onShot: (i, f) => got.add((i, f.path)),
                  );
                  results?.add(result);
                  done = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        return done ? result : -1;
      };
    }

    testWidgets('one button takes a shot and moves on; Skip leaves one out', (
      tester,
    ) async {
      final got = <(int, String)>[];
      await open(tester, got)();
      expect(nextLabel(tester), 'Photo 1 of 3: Front view');
      await press(tester, 'shots-take');
      expect(got, [(0, 'shot-1.jpg')]);
      expect(nextLabel(tester), 'Photo 2 of 3: Back view');
      // The row of small boxes: one has its photo.
      expect(
        find.descendant(
          of: find.byKey(const Key('shots-row')),
          matching: find.byIcon(SolarIconsBold.checkCircle),
        ),
        findsOneWidget,
      );

      await press(tester, 'shots-skip');
      expect(nextLabel(tester), 'Photo 3 of 3: Left side');
      expect(got, hasLength(1));
      // The skip is said on screen, so the press is seen.
      expect(find.text('Skipped: Back view'), findsOneWidget);
      // On the last shot Skip goes; Done is the way out.
      expect(find.byKey(const Key('shots-skip')), findsNothing);
      expect(find.text('Done'), findsOneWidget);

      // The last shot closes the camera.
      await press(tester, 'shots-take');
      expect(got, [(0, 'shot-1.jpg'), (2, 'shot-2.jpg')]);
      expect(find.byKey(const Key('shots-take')), findsNothing);
      expect(camera.stopped, isTrue);
    });

    testWidgets('Skip is on the left and Done on the right', (tester) async {
      await open(tester, <(int, String)>[])();
      final skip = tester.getCenter(find.byKey(const Key('shots-skip')));
      final take = tester.getCenter(find.byKey(const Key('shots-take')));
      final done = tester.getCenter(find.byKey(const Key('shots-close')));
      expect(skip.dx, lessThan(take.dx));
      expect(take.dx, lessThan(done.dx));
    });

    testWidgets('the gallery fills this shot and the ones after it', (
      tester,
    ) async {
      final asked = <int>[];
      pickShotsFromGallery = (limit) async {
        asked.add(limit);
        return [XFile('g-1.jpg'), XFile('g-2.jpg')];
      };
      final got = <(int, String)>[];
      final results = <int?>[];
      await open(tester, got, results: results)();
      await press(tester, 'shots-take');
      await press(tester, 'shots-gallery');
      expect(asked, [2]);
      expect(got, [(0, 'shot-1.jpg'), (1, 'g-1.jpg'), (2, 'g-2.jpg')]);
      // The last place filled: the camera closes, counting all three.
      expect(find.byKey(const Key('shots-take')), findsNothing);
      expect(results, [3]);
    });

    testWidgets('fewer from the gallery: the camera goes on to the next', (
      tester,
    ) async {
      pickShotsFromGallery = (limit) async => [XFile('g-1.jpg')];
      final got = <(int, String)>[];
      await open(tester, got)();
      await press(tester, 'shots-gallery');
      expect(got, [(0, 'g-1.jpg')]);
      expect(nextLabel(tester), 'Photo 2 of 3: Back view');
      await press(tester, 'shots-take');
      expect(got, [(0, 'g-1.jpg'), (1, 'shot-1.jpg')]);
    });

    testWidgets('a live-only shot is never filled from the gallery', (
      tester,
    ) async {
      final asked = <int>[];
      pickShotsFromGallery = (limit) async {
        asked.add(limit);
        return [for (var i = 0; i < limit; i++) XFile('g-$i.jpg')];
      };
      final got = <(int, String)>[];
      await open(tester, got, liveOnly: const {2})();
      await press(tester, 'shots-gallery');
      expect(asked, [2]);
      expect(got, [(0, 'g-0.jpg'), (1, 'g-1.jpg')]);
      expect(nextLabel(tester), 'Photo 3 of 3: Left side');
      expect(find.byKey(const Key('shots-gallery')), findsNothing);
    });

    testWidgets('no camera: the gallery still works', (tester) async {
      camera = _FakeCamera(opens: false);
      pickShotsFromGallery = (limit) async => [XFile('g-1.jpg')];
      final got = <(int, String)>[];
      final results = <int?>[];
      await open(tester, got, results: results)();
      expect(find.byKey(const Key('shots-failed')), findsOneWidget);
      await press(tester, 'shots-gallery');
      await press(tester, 'shots-close');
      expect(got, [(0, 'g-1.jpg')]);
      // Something was chosen, so the caller does not fall back to the
      // phone's own camera.
      expect(results, [1]);
    });

    testWidgets('Done on the first shot keeps nothing and closes', (
      tester,
    ) async {
      final got = <(int, String)>[];
      await open(tester, got)();
      await press(tester, 'shots-close');
      expect(find.byKey(const Key('shots-take')), findsNothing);
      expect(got, isEmpty);
    });

    testWidgets('Back keeps what was taken and closes', (tester) async {
      final got = <(int, String)>[];
      await open(tester, got)();
      await press(tester, 'shots-take');
      final popped = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(popped, isTrue);
      expect(find.byKey(const Key('shots-take')), findsNothing);
      expect(got, hasLength(1));
    });

    testWidgets('a moving guide shows what to do, then clears', (tester) async {
      final got = <(int, String)>[];
      await open(
        tester,
        got,
        guides: const [
          ShotGuide.phoneFront,
          ShotGuide.phoneTurnOver,
          ShotGuide.phoneLeft,
        ],
      )();
      expect(guideWords(tester), 'Show the front of the phone');
      await tester.tap(find.byKey(const Key('shots-take')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      // Mid-turn: the phone is drawn turning over.
      expect(find.byType(ShotGuideAnimation), findsOneWidget);
      expect(guideWords(tester), 'Turn the phone over');
      // It never stands in the way of the button.
      await tester.tap(find.byKey(const Key('shots-take')));
      await tester.pumpAndSettle();
      expect(got, hasLength(2));
      expect(guideWords(tester), 'Turn the phone to show its left side');
    });

    testWidgets('a camera that will not open says so and gives back null', (
      tester,
    ) async {
      camera = _FakeCamera(opens: false);
      final got = <(int, String)>[];
      await open(tester, got)();
      expect(find.byKey(const Key('shots-failed')), findsOneWidget);
      await press(tester, 'shots-close');
      expect(find.byKey(const Key('shots-failed')), findsNothing);
    });

    testWidgets('every guide draws without overflowing', (tester) async {
      for (final g in ShotGuide.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 320,
              height: 400,
              child: ShotGuideAnimation(key: ValueKey(g), guide: g),
            ),
          ),
        );
        for (var ms = 0; ms <= 2600; ms += 200) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('the Buy phone form', () {
    testWidgets('the camera stays open across the phone photos', (
      tester,
    ) async {
      final shop = _Shop();
      await pf.pumpForm(tester, photos: shop);
      await pf.tapKey(tester, 'photo-front');
      await press(tester, 'photo-take');
      expect(nextLabel(tester), 'Photo 1 of 6: Front view');
      await press(tester, 'shots-take');
      await press(tester, 'shots-skip');
      await press(tester, 'shots-take');
      await press(tester, 'shots-close');
      expect(filled('photo-front'), isTrue);
      expect(filled('photo-back'), isFalse);
      expect(filled('photo-left'), isTrue);
      expect(filled('photo-right'), isFalse);
      expect(shop.single, 0);
      expect(find.text('2 photos saved'), findsOneWidget);
    });

    testWidgets('the ID card front, back and the seller in one go', (
      tester,
    ) async {
      final shop = _Shop();
      await pf.pumpForm(tester, photos: shop);
      // The ID part shows once the seller is chosen (owner, 2026-12-21).
      await pf.pickSeller(tester, 'rames', 'c-ramesh');
      await pf.tapKey(tester, 'step1-idcard-front');
      await press(tester, 'photo-take');
      expect(guideWords(tester), 'Show the front of the ID card');
      await press(tester, 'shots-take');
      expect(guideWords(tester), 'Turn the ID card over');
      await press(tester, 'shots-take');
      expect(guideWords(tester), "Point the camera at the seller's face");
      await press(tester, 'shots-take');
      expect(find.byKey(const Key('shots-take')), findsNothing);
      expect(filled('step1-idcard-front'), isTrue);
      expect(filled('step1-idcard-back'), isTrue);
      expect(filled('step1-idcard-face'), isTrue);
    });

    testWidgets('the ID card sides from the gallery, the seller live', (
      tester,
    ) async {
      final asked = <int>[];
      pickShotsFromGallery = (limit) async {
        asked.add(limit);
        return [XFile('card-front.jpg'), XFile('card-back.jpg')];
      };
      final shop = _Shop();
      await pf.pumpForm(tester, photos: shop);
      // The ID part shows once the seller is chosen (owner, 2026-12-21).
      await pf.pickSeller(tester, 'rames', 'c-ramesh');
      await pf.tapKey(tester, 'step1-idcard-front');
      await press(tester, 'photo-take');
      await press(tester, 'shots-gallery');
      // Only the card's two sides; the seller's face stays live.
      expect(asked, [2]);
      expect(guideWords(tester), "Point the camera at the seller's face");
      expect(find.byKey(const Key('shots-gallery')), findsNothing);
      await press(tester, 'shots-close');
      expect(shop.taken, ['card-front.jpg', 'card-back.jpg']);
      expect(filled('step1-idcard-front'), isTrue);
      expect(filled('step1-idcard-back'), isTrue);
      expect(filled('step1-idcard-face'), isFalse);
    });

    testWidgets('no camera: one photo the old way', (tester) async {
      camera = _FakeCamera(opens: false);
      final shop = _Shop();
      await pf.pumpForm(tester, photos: shop);
      await pf.tapKey(tester, 'photo-front');
      await press(tester, 'photo-take');
      await press(tester, 'shots-close');
      expect(shop.single, 1);
      expect(filled('photo-front'), isTrue);
      expect(filled('photo-back'), isFalse);
    });
  });

  testWidgets('a photo strip keeps the camera open too', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final shop = _Shop();
    final added = <String>[];
    await tester.pumpWidget(
      Provider<PhotoUploader>.value(
        value: shop,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => PhotoStrip(
                photos: added,
                onAdd: (url) async => setState(() => added.add(url)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('photo-empty-0')));
    await tester.pumpAndSettle();
    await press(tester, 'photo-take');
    expect(nextLabel(tester), 'Photo 1');
    // Plain extra photos have no Skip: Done closes the camera.
    expect(find.byKey(const Key('shots-skip')), findsNothing);
    await press(tester, 'shots-take');
    expect(nextLabel(tester), 'Photo 2');
    await press(tester, 'shots-take');
    await press(tester, 'shots-take');
    await press(tester, 'shots-close');
    expect(added, hasLength(3));
    expect(shop.single, 0);
    expect(find.text('3 photos saved'), findsOneWidget);
  });
}
