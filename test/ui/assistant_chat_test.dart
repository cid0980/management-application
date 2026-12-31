// The assistant's chat (owner, 30 December 2026). Names are made up.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/listening/ear.dart';
import 'package:fm_shop/data/listening/listen_store.dart';
import 'package:fm_shop/data/photo_uploader.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/shop_photos.dart';
import 'package:fm_shop/domain/assistant/talk/repair_talk.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/inventory/purchase_draft.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/assistant/assistant_chat.dart';
import 'package:fm_shop/ui/screens/assistant/chat_parts.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:provider/provider.dart';

Future<InMemoryDraftStore> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  double text = 1,
  bool auth = false,
  ListenStore? languages,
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
        ChangeNotifierProvider<ExpenseRepository>.value(
          value: InMemoryExpenseStore(),
        ),
        Provider<PhotoUploader>.value(value: _Photos()),
        if (languages != null) ...[
          ChangeNotifierProvider<ListenStore>.value(value: languages),
          ChangeNotifierProvider<Ear>(
            create: (_) => Ear(_Heard(), microphone: _Mic()),
          ),
        ],
        if (auth) ChangeNotifierProvider<AuthState>(create: (_) => AuthState()),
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

/// Somebody says one thing to the microphone.
class _Mic implements Microphone {
  @override
  Future<bool> allowed() async => true;
  @override
  Future<Stream<Uint8List>> open(int rate) async =>
      Stream.value(Uint8List(rate));
  @override
  Future<void> close() async {}
}

class _Heard implements Transcriber {
  @override
  Future<void> warm(String language) async {}
  @override
  Future<String> words(String language, Float32List samples) async =>
      'Samsung Galaxy A12 is coming in.';
  @override
  void rest() {}
}

/// A language that is on this phone already.
class _Downloaded extends ListenStore {
  _Downloaded(this.there);
  final bool there;
  @override
  String languageFor(String app) => there ? 'en' : '';
}

/// A gallery that always has the photos asked for.
class _Photos implements PhotoUploader {
  var _n = 0;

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
  bool get shootsInARow => false;
  @override
  Future<String?> uploadTaken(XFile file, {PhotoProgress? onProgress}) async =>
      null;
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
    // Two ticked at once: the place tapped and the next one.
    for (var i = 1; i <= 2; i++) {
      onCount?.call(i, 2);
      await onEach(_next());
    }
    return 2;
  }
}

Future<void> _tap(WidgetTester tester, String key) async {
  final it = find.byKey(Key(key));
  expect(
    it,
    findsOneWidget,
    reason:
        '$key is not among: '
        '${tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).join(' | ')}',
  );
  await tester.ensureVisible(it);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  /// Up to the photos: the phone, with everything its form asks.
  Future<void> aPhone(WidgetTester tester) async {
    await _say(tester, 'samsung galaxy a12 is coming in 8gb 128gb');
    await _tap(tester, 'chat-pick-works');
    await _tap(tester, 'chat-skip');
    await _say(tester, '356938035643809');
  }

  /// A photo into the place [name], from the gallery.
  Future<void> photo(WidgetTester tester, String key) async {
    await _tap(tester, key);
    await tester.tap(find.byKey(const Key('photo-choose')));
    await tester.pumpAndSettle();
  }

  testWidgets('buys a phone, signs it here and saves it here', (tester) async {
    await _pump(tester);
    await _say(tester, 'samsung galaxy a12 is coming in 8gb 128gb');
    expect(find.text('Got it.'), findsOneWidget);
    expect(find.text('Does it switch on and work?'), findsOneWidget);
    await _tap(tester, 'chat-pick-works');
    expect(find.text('What colour?'), findsOneWidget);
    await _tap(tester, 'chat-skip');
    expect(find.byKey(const Key('chat-scan')), findsOneWidget);
    await _say(tester, '356938035643809');
    // The photos: the front is a must, as on the form, however it is asked.
    expect(find.byKey(const Key('chat-photo-strip')), findsOneWidget);
    expect(find.byKey(const Key('chat-skip')), findsNothing);
    await _say(tester, 'skip');
    expect(find.byKey(const Key('chat-photo-strip')), findsWidgets);
    await photo(tester, 'chat-photo-front-empty');
    await _tap(tester, 'chat-photos-done');
    await _say(tester, '6500');
    await _tap(tester, 'chat-pick-full');
    await _tap(tester, 'chat-pick-UPI');
    await _say(tester, '9000');
    // Found while the name is typed (owner, 31 Dec 2026).
    await tester.enterText(find.byKey(const Key('chat-box')), 'ram');
    await tester.pump();
    await _tap(tester, 'chat-person-c1');
    // The kinds of ID, each opening its small form.
    await _tap(tester, 'chat-id-Aadhaar');
    await tester.enterText(
      find.byKey(const Key('chat-new-id')),
      '123456789012',
    );
    await _tap(tester, 'chat-new-id-done');
    expect(find.textContaining('123456789012'), findsWidgets);
    expect(find.byKey(const Key('chat-id-strip')), findsOneWidget);
    await _tap(tester, 'chat-skip');
    expect(find.byKey(const Key('chat-seller-photo')), findsOneWidget);
    await _tap(tester, 'chat-skip');
    // Signed in the chat.
    expect(find.byKey(const Key('signature-pad')), findsOneWidget);
    await _tap(tester, 'signature-pad');
    await tester.drag(
      find.descendant(
        of: find.byKey(const Key('signature-full-pad')),
        matching: find.byKey(const Key('signature-pad')),
      ),
      const Offset(120, 40),
    );
    await tester.pump();
    // Making the picture takes real time.
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('signature-done')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    await _tap(tester, 'chat-signed');
    expect(find.byKey(const Key('chat-save')), findsOneWidget);
    // Changed from the list, with its pen, and by saying so.
    await _tap(tester, 'chat-fact-ram');
    expect(find.text('How much RAM?'), findsOneWidget);
    await _say(tester, '6');
    await _say(tester, 'change colour to blue');
    expect(find.text('6GB'), findsWidgets);
    await _tap(tester, 'chat-save');
    final stock = tester
        .element(find.byType(AssistantChat))
        .read<SecondHandRepository>();
    final d = stock.devices.firstWhere((d) => d.model == 'Galaxy A12');
    expect((d.ram, d.colour, d.sellerPhone), ('6GB', 'Blue', '9876543210'));
    expect(d.sellerIdProof, 'Aadhaar 123456789012');
    expect(d.sellerSignature, isNotEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a form can be cancelled from the top', (tester) async {
    final drafts = await _pump(tester);
    await _tap(tester, 'chat-buy');
    expect(find.byKey(const Key('chat-cancel')), findsOneWidget);
    await _tap(tester, 'chat-cancel');
    expect(find.byKey(const Key('chat-cancel')), findsNothing);
    expect(await drafts.list(kPurchaseDraftPrefix), isEmpty);
    expect(find.byKey(const Key('chat-repair')), findsOneWidget);
  });

  testWidgets('a repair is taken in and saved here', (tester) async {
    await _pump(tester);
    await _say(tester, 'redmi note 12 display broken repair estimate 1500');
    await _tap(tester, 'chat-pick-works');
    await _tap(tester, 'chat-pick-$kUnread');
    await _tap(tester, 'chat-skip');
    // One photo is a must.
    expect(find.byKey(const Key('chat-skip')), findsNothing);
    await photo(tester, 'chat-photo-back-empty');
    await _tap(tester, 'chat-photos-done');
    await _tap(tester, 'chat-skip');
    await _tap(tester, 'chat-day-1');
    await _say(tester, '98765 43210');
    await _tap(tester, 'chat-yes');
    await _tap(tester, 'chat-save');
    final orders = tester
        .element(find.byType(AssistantChat))
        .read<ServiceRepository>()
        .orders;
    expect(orders.single.model, 'Redmi Note 12');
    expect(orders.single.estimatedPrice, 1500);
    expect(orders.single.customerPhone, '9876543210');
    expect(orders.single.photos, hasLength(2));
  });

  testWidgets('"No display" is understood, bought or repaired', (tester) async {
    for (final start in ['chat-buy', 'chat-repair']) {
      await _pump(tester);
      await _tap(tester, start);
      await _say(tester, 'samsung a12');
      if (start == 'chat-buy') await _say(tester, '4gb 64gb');
      await _tap(tester, 'chat-pick-noDisplay');
      expect(find.textContaining('I did not get'), findsNothing);
      expect(find.text('No display'), findsWidgets);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a number typed offers people, and somebody new', (tester) async {
    await _pump(tester);
    await _say(tester, 'redmi note 12 display broken repair estimate 1500');
    await _tap(tester, 'chat-pick-works');
    await _tap(tester, 'chat-pick-$kUnread');
    await _tap(tester, 'chat-skip');
    await photo(tester, 'chat-photo-front-empty');
    await _tap(tester, 'chat-photos-done');
    await _tap(tester, 'chat-skip');
    await _tap(tester, 'chat-skip');
    await tester.enterText(find.byKey(const Key('chat-box')), '98');
    await tester.pump();
    expect(find.byKey(const Key('chat-person-c1')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('chat-box')), '9000011111');
    await tester.pump();
    expect(find.byKey(const Key('chat-person-c1')), findsNothing);
    // The shop's own form for somebody new.
    await _tap(tester, 'chat-person-new');
    await tester.enterText(find.byKey(const Key('chat-new-name')), 'Selvi');
    await tester.pump();
    await _tap(tester, 'chat-new-save');
    expect(find.byKey(const Key('chat-save')), findsOneWidget);
    expect(find.text('Selvi'), findsWidgets);
  });

  testWidgets('money spent is written down', (tester) async {
    await _pump(tester, auth: true);
    await _say(tester, 'spent 60 on tea cash');
    if (find.byKey(const Key('chat-skip')).evaluate().isNotEmpty) {
      await _tap(tester, 'chat-skip');
    }
    await _tap(tester, 'chat-save');
    final e = tester
        .element(find.byType(AssistantChat))
        .read<ExpenseRepository>()
        .expenses
        .firstWhere((e) => e.amount == 60);
    expect(e.amount, 60);
    expect(find.byKey(const Key('chat-cancel')), findsNothing);
  });

  testWidgets('what is spoken is answered like what is typed', (tester) async {
    await _pump(tester, languages: _Downloaded(true));
    await _tap(tester, 'chat-mic');
    expect(find.text('Samsung Galaxy A12 is coming in.'), findsOneWidget);
    expect(find.text('Galaxy A12'), findsOneWidget);
    // Typing brings the send button in the microphone's place.
    await tester.enterText(find.byKey(const Key('chat-box')), 'a');
    await tester.pump();
    expect(find.byKey(const Key('chat-mic')), findsNothing);
    expect(find.byKey(const Key('chat-send')), findsOneWidget);
  });

  testWidgets('no language yet: the list, and the size before a download', (
    tester,
  ) async {
    await _pump(tester, languages: _Downloaded(false));
    await _tap(tester, 'chat-mic');
    expect(find.text('தமிழ்'), findsOneWidget);
    expect(find.text('138 MB'), findsOneWidget);
    await _tap(tester, 'ear-download-ta');
    expect(find.textContaining('138 MB. Use Wi-Fi'), findsOneWidget);
    expect(find.byKey(const Key('ear-download-yes')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('answers rise in after the dots', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byKey(const Key('chat-box')), 'buy a phone');
    await tester.pump();
    await tester.tap(find.byKey(const Key('chat-send')));
    await tester.pump();
    expect(find.text('buy a phone'), findsOneWidget);
    expect(find.byType(ChatTyping), findsOneWidget);
    expect(find.text('Which brand is it?'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(ChatTyping), findsNothing);
    expect(find.text('Which brand is it?'), findsOneWidget);
  });

  testWidgets('a brand and model told are not offered again', (tester) async {
    await _pump(tester);
    await aPhone(tester);
    await tester.enterText(find.byKey(const Key('chat-box')), 'sam');
    await tester.pump();
    expect(find.text('Samsung'), findsNothing);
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
