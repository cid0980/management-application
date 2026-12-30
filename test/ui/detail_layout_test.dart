import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/shop_photos.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/detail_layout.dart';
import 'package:fm_shop/ui/widgets/shop_photo_image.dart';

/// A 1×1 PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

Widget _page(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: ListView(children: [child])),
);

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(_page(child));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the first photo on top loads by itself, the next waits', (
    tester,
  ) async {
    // Not settled: with no server here it goes on loading.
    await tester.pumpWidget(
      _page(
        const DetailHero(
          photos: [
            'fs://shops/s1/photos/202612/not-here.jpg',
            'fs://shops/s1/photos/202612/nor-here.jpg',
          ],
          summary: Text('Redmi Note 12'),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(ShopPhotoImage), findsOneWidget);
    expect(find.text('Tap to view'), findsNothing);
    await tester.drag(find.byType(PageView), const Offset(-700, 0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // Not downloaded: it says how to see it.
    expect(find.text('Tap to view'), findsOneWidget);
    expect(find.text('Redmi Note 12'), findsOneWidget);
  });

  testWidgets('a photo already on the phone shows straight away', (
    tester,
  ) async {
    const ref = 'fs://shops/s1/photos/202612/here.jpg';
    PhotoBytes.instance.remember(ref, _png);
    await _pump(
      tester,
      const DetailHero(photos: [ref], summary: Text('Redmi Note 12')),
    );
    expect(find.text('Tap to view'), findsNothing);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('a folded section opens with a tap and folds again', (
    tester,
  ) async {
    await _pump(
      tester,
      FoldRow(
        keyName: 'money',
        title: 'Money',
        summary: '₹12,000',
        child: const Card(key: Key('money-card'), child: Text('All of it')),
      ),
    );
    expect(find.text('₹12,000'), findsOneWidget);
    expect(find.byKey(const Key('money-card')), findsNothing);
    await tester.tap(find.byKey(const Key('fold-money')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('money-card')), findsOneWidget);
    await tester.tap(find.byKey(const Key('fold-money-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('money-card')), findsNothing);
  });

  testWidgets('a record with no photo shows its initials', (tester) async {
    await _pump(
      tester,
      const DetailHero(initials: 'RK', summary: Text('Ravi K')),
    );
    expect(find.text('RK'), findsOneWidget);
    expect(find.text('Ravi K'), findsOneWidget);
  });
}
