// Fix prompt 108, B2 and B3: after a bill, a hand-over or a phone returned
// unrepaired, one tap opens WhatsApp for that number with the text ready.
// Never automatic: nothing opens without the tap.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/contact_buttons.dart';
import 'package:fm_shop/ui/widgets/shop_picture.dart';

void main() {
  testWidgets('Send on WhatsApp opens wa.me for the number, message ready; '
      'Not now opens nothing', (tester) async {
    final opened = <Uri>[];
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold(body: SizedBox());
          },
        ),
      ),
    );
    Future<void> offer() => offerThankYou(
      ctx,
      phone: '98765 43210',
      message: 'Thank you, Ravi',
      open: (_, uri) async => opened.add(uri),
    );

    // Not now: nothing.
    final first = offer();
    await tester.pumpAndSettle();
    expect(find.text('Thank you, Ravi'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await first;
    expect(opened, isEmpty);

    // One tap: WhatsApp for that number, with the text.
    final second = offer();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('thank-you-send')));
    await tester.pumpAndSettle();
    await second;
    expect(opened.single.host, 'wa.me');
    expect(opened.single.path, '/919876543210');
    expect(opened.single.queryParameters['text'], 'Thank you, Ravi');
  });

  testWidgets('a sheet used for a second case can have its own heading', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold(body: SizedBox());
          },
        ),
      ),
    );
    final done = offerThankYou(
      ctx,
      phone: '98765 43210',
      message: 'Your phone could not be repaired',
      title: 'Tell the customer on WhatsApp?',
      open: (_, _) async {},
    );
    await tester.pumpAndSettle();
    expect(find.text('Tell the customer on WhatsApp?'), findsOneWidget);
    expect(find.text('Say thank you on WhatsApp?'), findsNothing);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await done;
  });

  testWidgets('after a sale the sheet shows the sale-done picture above its '
      'heading; other uses have none', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold(body: SizedBox());
          },
        ),
      ),
    );
    final withPicture = offerThankYou(
      ctx,
      phone: '98765 43210',
      message: 'Thank you, Ravi',
      picture: Picture.success,
      open: (_, _) async {},
    );
    await tester.pumpAndSettle();
    final picture = find.byKey(const Key('picture-success'));
    expect(picture, findsOneWidget);
    expect(
      tester.getBottomLeft(picture).dy,
      lessThanOrEqualTo(
        tester.getTopLeft(find.text('Say thank you on WhatsApp?')).dy,
      ),
    );
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await withPicture;

    final without = offerThankYou(
      ctx,
      phone: '98765 43210',
      message: 'Thank you, Ravi',
      open: (_, _) async {},
    );
    await tester.pumpAndSettle();
    expect(find.text('Thank you, Ravi'), findsOneWidget);
    expect(find.byType(ShopPicture), findsNothing);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await without;
  });

  testWidgets('an extra button (Print declaration after a purchase) sits '
      'beside the message and does not close the sheet', (tester) async {
    late BuildContext ctx;
    var printed = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold(body: SizedBox());
          },
        ),
      ),
    );
    final done = offerThankYou(
      ctx,
      phone: '98765 43210',
      message: 'Thank you, Ravi',
      extraAction: OutlinedButton(
        key: const Key('extra'),
        onPressed: () => printed++,
        child: const Text('Print declaration'),
      ),
      open: (_, _) async {},
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('extra')));
    await tester.pumpAndSettle();
    expect(printed, 1);
    expect(find.text('Thank you, Ravi'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await done;
  });
}
