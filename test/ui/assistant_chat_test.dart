// The assistant's chat (owner, 30 December 2026). Names are made up.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/inventory/purchase_draft.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/assistant/assistant_chat.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:provider/provider.dart';

Future<InMemoryDraftStore> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  double text = 1,
}) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final drafts = InMemoryDraftStore();
  final stock = InMemorySecondHandStore(
    seed: [
      SecondHandDevice(
        id: 'p1',
        brand: 'Samsung',
        model: 'Galaxy A15',
        ram: '4GB',
        rom: '64GB',
        purchasePrice: 5000,
        askingPrice: 8000,
        sellerName: 'Kumar',
        purchasedAt: DateTime.now(),
      ),
    ],
  );
  final settings = InMemorySettingsStore();
  final service = InMemoryServiceStore(seed: const []);
  final customers = InMemoryCustomerStore(
    seed: const [Customer(id: 'c1', name: 'Ramesh K', phone: '9876543210')],
  );
  final products = InMemoryProductStore(
    seed: const [
      Product(
        id: 'g',
        name: 'T15',
        category: 'Tempered Glass',
        stockCount: 4,
        compatibleModels: ['SAM A15/A24/RM NOTE8'],
      ),
    ],
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        ChangeNotifierProvider<SecondHandRepository>.value(value: stock),
        ChangeNotifierProvider<ServiceRepository>.value(value: service),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<ProductRepository>.value(value: products),
        Provider<DraftStore>.value(value: drafts),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: text,
          maxScaleFactor: text,
          child: const GreenWhitePage(child: Scaffold(body: AssistantChat())),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return drafts;
}

Future<void> _say(WidgetTester tester, String words) async {
  await tester.enterText(find.byKey(const Key('chat-box')), words);
  await tester.pump();
  await tester.tap(find.byKey(const Key('chat-send')));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('buys a phone, one question at a time', (tester) async {
    await _pump(tester);
    await _say(tester, 'samsung galaxy a12 is coming in 8gb 128gb');
    expect(find.text('Got it.'), findsOneWidget);
    expect(find.text('Galaxy A12'), findsOneWidget);
    expect(find.text('Does it switch on and work?'), findsOneWidget);
    await _tap(tester, 'chat-pick-works');
    expect(find.text('What colour?'), findsOneWidget);
    await _tap(tester, 'chat-skip');
    expect(find.byKey(const Key('chat-scan')), findsOneWidget);
    await _say(tester, '356938035643809');
    // The photos, with a place for each side.
    expect(find.byKey(const Key('chat-photo-strip')), findsOneWidget);
    await _tap(tester, 'chat-skip');
    await _say(tester, '6500');
    await _tap(tester, 'chat-pick-full');
    await _tap(tester, 'chat-pick-UPI');
    await _say(tester, '9000');
    await _say(tester, '98765 43210');
    expect(
      find.text('Is this Ramesh K? They are in your customers.'),
      findsOneWidget,
    );
    await _tap(tester, 'chat-yes');
    await _tap(tester, 'chat-skip');
    expect(find.byKey(const Key('chat-seller-photo')), findsOneWidget);
    await _tap(tester, 'chat-skip');
    expect(find.byKey(const Key('chat-id-strip')), findsOneWidget);
    await _tap(tester, 'chat-skip');
    expect(
      find.text('That is everything. Check it, then sign and save.'),
      findsOneWidget,
    );
    // Changed from the list, with its pen.
    await _tap(tester, 'chat-fact-ram');
    expect(find.text('How much RAM?'), findsOneWidget);
    await _say(tester, '6');
    // Changed by saying so, too: the colour was skipped.
    await _say(tester, 'change colour to blue');
    expect(find.text('Blue'), findsWidgets);
    expect(find.text('6GB'), findsWidgets);
    expect(find.byKey(const Key('chat-open-form')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('left half way, it is kept as a draft on Mobiles', (
    tester,
  ) async {
    final drafts = await _pump(tester);
    await _say(tester, 'vivo y21 is coming in 4gb 64gb');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    final kept = await drafts.list(kPurchaseDraftPrefix);
    expect(kept.single.values, containsPair('model', 'Y21'));
  });

  testWidgets('a misspelt brand is asked before it goes in', (tester) async {
    await _pump(tester);
    await _tap(tester, 'chat-buy');
    await _say(tester, 'samsug');
    expect(find.text('Did you mean Samsung?'), findsOneWidget);
    await _tap(tester, 'chat-yes');
    expect(find.text('Which model?'), findsOneWidget);
  });

  testWidgets('the words offered while typing go into the box', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byKey(const Key('chat-box')), 'sam');
    await tester.pump();
    await tester.tap(find.byKey(const Key('chat-offer-0')));
    await tester.pump();
    final box = tester.widget<TextField>(find.byKey(const Key('chat-box')));
    expect(box.controller!.text, 'Samsung ');
  });

  testWidgets('finds a mobile, and the products that fit it', (tester) async {
    await _pump(tester);
    await _say(tester, 'do we have samsung a15 available?');
    expect(find.text('2 found for "samsung a15".'), findsOneWidget);
    expect(find.byKey(const Key('hit-phone-p1')), findsOneWidget);
    expect(find.byKey(const Key('hit-product-g')), findsOneWidget);
    await _say(tester, 'find nokia 3310');
    expect(find.text('Nothing here for "nokia 3310".'), findsOneWidget);
  });

  testWidgets('answers what came in today and the repairs', (tester) async {
    await _pump(tester);
    await _tap(tester, 'chat-phones');
    expect(find.text('Mobiles in today: 1. They cost ₹5,000.'), findsOneWidget);
    expect(find.textContaining('from Kumar'), findsOneWidget);
    await _say(tester, 'how many repairs today?');
    expect(find.text('handed over'), findsOneWidget);
  });

  testWidgets('a question in the middle of a form goes back to the form', (
    tester,
  ) async {
    await _pump(tester);
    await _say(tester, 'buy a phone');
    await _say(tester, 'how many repairs today?');
    expect(find.text('Which brand is it?'), findsNWidgets(2));
  });

  for (final lang in ['ta', 'hi']) {
    testWidgets('fits a small phone with big text ($lang)', (tester) async {
      await _pump(tester, locale: Locale(lang), text: 1.3);
      await _say(tester, 'samsung a12 coming in 4gb 64gb');
      await _tap(tester, 'chat-pick-works');
      await _tap(tester, 'chat-skip');
      expect(tester.takeException(), isNull);
      await _say(tester, 'find a15');
      expect(tester.takeException(), isNull);
    });
  }
}
