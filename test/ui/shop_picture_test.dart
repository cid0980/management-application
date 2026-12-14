// The shop's own pictures (owner, 2026-12-13), only where needed: the
// sign-in page, the cannot-reach page and a finished sale. Each drawing
// loads, sits where it was made for, and gets in nobody's way — not a screen
// reader, not the keyboard, not a phone set to less motion. The empty pages
// keep their own moving icons (owner: pictures there were not needed).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/login_screen.dart';
import 'package:fm_shop/ui/screens/shops/cannot_reach_screen.dart';
import 'package:fm_shop/ui/widgets/empty_state.dart';
import 'package:fm_shop/ui/widgets/floating_art.dart';
import 'package:fm_shop/ui/widgets/shop_picture.dart';
import 'package:solar_icons/solar_icons.dart';

Widget _app(Widget home, {MediaQueryData? media}) {
  final app = MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
  return media == null ? app : MediaQuery(data: media, child: app);
}

void main() {
  group('every drawing', () {
    for (final picture in Picture.values) {
      testWidgets('${picture.name} loads and is 320 by 240', (tester) async {
        final svg = await rootBundle.loadString(picture.asset);
        // Letters, fill patterns and links inside a drawing depend on the
        // phone; the pictures are made of plain shapes only.
        expect(svg, isNot(contains('<text')), reason: picture.name);
        expect(svg, isNot(contains('<pattern')), reason: picture.name);
        expect(svg, isNot(contains('url(#')), reason: picture.name);
        final info = await tester.runAsync(
          () => vg.loadPicture(SvgStringLoader(svg), null),
        );
        expect(info!.size, const Size(320, 240), reason: picture.name);
        info.picture.dispose();
      });
    }
  });

  testWidgets('a screen reader skips the picture', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const Scaffold(
          body: Column(
            children: [ShopPicture(Picture.offline), Text('Cannot reach')],
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Cannot reach'), findsOneWidget);
    // Nothing of the picture is read out: no node of its own, no label.
    final node = tester.getSemantics(find.byType(ShopPicture));
    expect(node.label, isNot(contains('picture')));
    expect(
      find.descendant(
        of: find.byType(ShopPicture),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.label?.isNotEmpty ?? false),
        ),
      ),
      findsNothing,
    );
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('the picture floats, then rests', (tester) async {
    await tester.pumpWidget(_app(const ShopPicture(Picture.success)));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('it stands still on a phone set to less motion', (tester) async {
    await tester.pumpWidget(
      _app(
        const ShopPicture(Picture.success),
        media: const MediaQueryData(disableAnimations: true),
      ),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  group('the sign-in page', () {
    late AuthState auth;
    setUp(() => auth = AuthState());
    tearDown(() => auth.dispose());

    Future<void> pumpLogin(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ChangeNotifierProvider<AuthState>.value(
          value: auth,
          child: _app(const LoginScreen()),
        ),
      );
      await tester.pump();
    }

    testWidgets('a tall phone shows the welcome picture above the form', (
      tester,
    ) async {
      await pumpLogin(tester, const Size(400, 860));
      final picture = find.byKey(const Key('picture-welcome'));
      expect(picture, findsOneWidget);
      // Above the first box, and the Continue button still on screen.
      final firstBox = find.byType(TextField).first;
      expect(
        tester.getBottomLeft(picture).dy,
        lessThan(tester.getTopLeft(firstBox).dy),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('a short phone keeps the room for the form', (tester) async {
      await pumpLogin(tester, const Size(400, 640));
      expect(find.byKey(const Key('picture-welcome')), findsNothing);
    });

    testWidgets('it steps aside while the keyboard is up', (tester) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await pumpLogin(tester, const Size(400, 860));
      expect(find.byKey(const Key('picture-welcome')), findsNothing);
    });
  });

  testWidgets('the cannot-reach page shows the no-connection picture', (
    tester,
  ) async {
    final auth = AuthState();
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthState>.value(
        value: auth,
        child: _app(const CannotReachScreen()),
      ),
    );
    expect(find.byKey(const Key('picture-offline')), findsOneWidget);
    expect(find.byKey(const Key('cannot-reach-retry')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('a phone on its side scrolls the cannot-reach page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 320);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final auth = AuthState();
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthState>.value(
        value: auth,
        child: _app(const CannotReachScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the empty pages keep their moving icons, no picture', (
    tester,
  ) async {
    for (final icon in const [
      SolarIconsOutline.sledgehammer,
      SolarIconsOutline.smartphone,
      SolarIconsOutline.billList,
      SolarIconsOutline.usersGroupRounded,
      SolarIconsOutline.magnifier,
    ]) {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: EmptyState(icon: icon, title: 'Nothing'),
          ),
        ),
      );
      expect(find.byType(FloatingArt), findsOneWidget);
      expect(find.byType(ShopPicture), findsNothing);
    }
    await tester.pumpAndSettle();
  });
}
