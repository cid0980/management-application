// THE ASSISTANT BUTTON AND ITS MESSAGES, ON SCREEN
//
// `shop_messages_test.dart` holds the rules and their numbers down. This
// holds down what only a widget can get wrong: the button starts bottom
// left with the count on it, moves and stays where it was put, keeps out of
// the keyboard's way, speaks up once with its line, and its sheet (the new
// look, 2026-12-23) groups the messages, opens a name inside the same sheet
// and hides a message swiped left until tomorrow.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/enquiry_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/assistant/shop_messages.dart';
import 'package:fm_shop/domain/enquiries/enquiry.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/l10n/app_localizations_en.dart';
import 'package:fm_shop/l10n/app_localizations_hi.dart';
import 'package:fm_shop/l10n/app_localizations_ta.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:fm_shop/ui/widgets/assistant/assistant_bubble.dart';
import 'package:fm_shop/ui/widgets/assistant/assistant_hidden.dart';
import 'package:fm_shop/ui/widgets/assistant/assistant_words.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

ServiceOrder _ready() => ServiceOrder(
  id: 'r1',
  orderNumber: 'RO-1',
  customerId: 'c-ravi',
  customerName: 'Ravi',
  customerPhone: '9876543210',
  brand: 'Redmi',
  model: 'Note 12',
  status: 'Ready',
  completedAt: DateTime.now().subtract(const Duration(hours: 2)),
);

ServiceOrder _owing() => ServiceOrder(
  id: 'r2',
  orderNumber: 'RO-2',
  customerId: 'c-ravi',
  customerName: 'Ravi',
  customerPhone: '9876543210',
  brand: 'Vivo',
  model: 'Y20',
  status: 'Completed',
  finalPrice: 1200,
  creditLeft: 1200,
  completedAt: DateTime.now().subtract(const Duration(days: 3)),
);

const _size = Size(400, 800);

Future<void> _pump(
  WidgetTester tester, {
  bool isAdmin = true,
  List<ServiceOrder> orders = const [],
  List<Enquiry> asked = const [],
  List<SecondHandDevice> phones = const [],
}) async {
  tester.view.physicalSize = _size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(
    email: 'cid@shop.com',
    role: isAdmin ? Role.admin : Role.staff,
  );
  final customers = InMemoryCustomerStore(seed: const []);
  final products = InMemoryProductStore(seed: const []);
  final stock = InMemorySecondHandStore(seed: phones);
  final service = InMemoryServiceStore(seed: orders);
  final sales = InMemorySalesStore(
    seed: const [],
    stock: stock,
    products: products,
    customers: customers,
  );
  final enquiries = InMemoryEnquiryStore(seed: asked);
  for (final d in [
    auth,
    customers,
    products,
    stock,
    service,
    sales,
    enquiries,
  ]) {
    addTearDown(d.dispose);
  }
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<ProductRepository>.value(value: products),
        ChangeNotifierProvider<SecondHandRepository>.value(value: stock),
        ChangeNotifierProvider<ServiceRepository>.value(value: service),
        ChangeNotifierProvider<SalesRepository>.value(value: sales),
        ChangeNotifierProvider<EnquiryRepository>.value(value: enquiries),
      ],
      child: MaterialApp(
        theme: GreenWhitePage.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // As in the shell: the page's Scaffold, and the button over it
        // (outside it, so it sees the keyboard).
        home: const Stack(
          fit: StackFit.expand,
          children: [
            Scaffold(body: Center(child: Text('Page'))),
            Positioned.fill(child: AssistantBubble(barRoom: 55, plusRoom: 68)),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _bubble = find.byKey(const Key('assistant-bubble'));

void main() {
  setUp(() {
    AssistantBubble.enabled = true;
    AssistantBubble.resetPeek();
    AssistantHidden.instance.reset();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('starts bottom left, above the bar, with the count on it', (
    tester,
  ) async {
    await _pump(tester, orders: [_ready()]);
    final at = tester.getTopLeft(_bubble);
    expect(at.dx, AssistantBubble.margin);
    // Just above the bar (55) and its gap.
    expect(
      at.dy,
      _size.height - 55 - AssistantBubble.gap - AssistantBubble.size,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('assistant-badge')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a tap shows the messages in groups, with the day\'s sums', (
    tester,
  ) async {
    await _pump(tester, orders: [_ready(), _owing()]);
    await tester.tap(_bubble);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assistant-sheet')), findsOneWidget);
    expect(find.text('2 things need you.'), findsOneWidget);
    // The chips: what is ready, and what is still to collect.
    expect(find.text('1 ready'), findsOneWidget);
    expect(find.text('₹1,200 to collect'), findsOneWidget);
    // The groups, in order.
    final now = tester.getTopLeft(find.text('NEEDS YOU NOW'));
    final money = tester.getTopLeft(find.text('MONEY'));
    expect(now.dy, lessThan(money.dy));
    expect(find.textContaining('is ready to hand over.'), findsOneWidget);
    expect(find.textContaining('still owes ₹1,200'), findsOneWidget);
    // Each card's own button, and its record and date.
    expect(find.byKey(const Key('assistant-act-ready-r1')), findsOneWidget);
    expect(find.text('Hand over'), findsOneWidget);
    expect(find.text('Collect'), findsOneWidget);
    expect(find.textContaining('RO-1 · Ready since'), findsOneWidget);
  });

  testWidgets('a name opens the person inside the same sheet, and Back '
      'goes back to the list', (tester) async {
    await _pump(tester, orders: [_ready(), _owing()]);
    await tester.tap(_bubble);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('assistant-tap-ready-r1-customer')));
    await tester.pumpAndSettle();
    // One sheet: the person replaced the list, nothing stacked on top.
    expect(find.byKey(const Key('assistant-person')), findsOneWidget);
    expect(find.byKey(const Key('assistant-sheet')), findsNothing);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Their page'), findsOneWidget);
    // What Ravi owes, with Collect, from the same records as Due payments.
    expect(find.text('Owes you'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('assistant-person-owes')),
        matching: find.text('₹1,200'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('assistant-person-collect')), findsOneWidget);
    // His other open thing: the repair ready to hand over.
    expect(find.text('OPEN THINGS'), findsOneWidget);
    expect(
      find.byKey(const Key('assistant-person-act-ready-r1')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('assistant-person-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assistant-sheet')), findsOneWidget);
    expect(find.byKey(const Key('assistant-person')), findsNothing);

    // The phone's own Back does the same from a person.
    await tester.tap(find.byKey(const Key('assistant-tap-ready-r1-customer')));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    await nav.maybePop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assistant-sheet')), findsOneWidget);
  });

  // Owner, 2026-12-30.
  testWidgets('a phone they asked for came in: WhatsApp beside Call, with '
      'the message written', (tester) async {
    final sent = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        if (call.method == 'launch') {
          sent.add((call.arguments as Map)['url'] as String);
        }
        return true;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        null,
      ),
    );
    final now = DateTime.now();
    await _pump(
      tester,
      asked: [
        Enquiry(
          id: 'w',
          customerName: 'Ravi',
          customerPhone: '9876543210',
          about: 'Second-hand handset',
          brand: 'Samsung',
          model: 'M30',
          budget: 10000,
          askedAt: now.subtract(const Duration(days: 3)),
        ),
      ],
      phones: [
        SecondHandDevice(
          id: 'p1',
          brand: 'Samsung',
          model: 'M31',
          askingPrice: 10500,
          status: kAvailable,
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
      ],
    );
    await tester.tap(_bubble);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assistant-act-match:w:p1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('assistant-whatsapp-match:w:p1')));
    await tester.pumpAndSettle();
    final link = Uri.parse(sent.single);
    expect(link.host, 'wa.me');
    expect(
      link.queryParameters['text'],
      allOf(
        startsWith('Hello Ravi,'),
        contains(
          'You asked for a Samsung M30. A Samsung M31 has come in, '
          'price ₹10,500.',
        ),
      ),
    );
  });

  testWidgets('swiped left, a message hides until tomorrow; Undo brings it '
      'back', (tester) async {
    await _pump(tester, orders: [_ready(), _owing()]);
    await tester.tap(_bubble);
    await tester.pumpAndSettle();
    final card = find.byKey(const Key('assistant-msg-ready-r1'));
    expect(card, findsOneWidget);
    await tester.drag(card, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    expect(find.text('1 thing needs you.'), findsOneWidget);
    expect(AssistantHidden.instance.hides('ready-r1'), isTrue);
    // Kept on this phone for today.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(AssistantHidden.prefsKey), [
      '${AssistantHidden.dayOf(DateTime.now())}|ready-r1',
    ]);

    await tester.tap(find.byKey(const Key('assistant-undo')));
    await tester.pumpAndSettle();
    expect(card, findsOneWidget);
    expect(find.text('2 things need you.'), findsOneWidget);
  });

  testWidgets('a hidden message is not counted on the button', (tester) async {
    await _pump(tester, orders: [_ready()]);
    expect(
      find.descendant(
        of: find.byKey(const Key('assistant-badge')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    AssistantHidden.instance.hide('ready-r1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assistant-badge')), findsNothing);
  });

  testWidgets('it speaks up once with the top message, for a few seconds', (
    tester,
  ) async {
    AssistantBubble.peek = true;
    addTearDown(() => AssistantBubble.peek = false);
    await _pump(tester, orders: [_ready()]);
    final peek = find.byKey(const Key('assistant-peek'));
    expect(peek, findsOneWidget);
    expect(
      find.descendant(
        of: peek,
        matching: find.textContaining('is ready to hand over.'),
      ),
      findsOneWidget,
    );
    // Above the button.
    expect(
      tester.getBottomLeft(peek).dy,
      lessThan(tester.getTopLeft(_bubble).dy),
    );
    await tester.pump(AssistantBubble.peekFor + const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(peek, findsNothing);
  });

  testWidgets('a tap on its line opens the messages', (tester) async {
    AssistantBubble.peek = true;
    addTearDown(() => AssistantBubble.peek = false);
    await _pump(tester, orders: [_ready()]);
    await tester.tap(find.byKey(const Key('assistant-peek')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assistant-sheet')), findsOneWidget);
    expect(find.byKey(const Key('assistant-peek')), findsNothing);
  });

  testWidgets('staff see the work, not the money', (tester) async {
    await _pump(tester, isAdmin: false, orders: [_ready(), _owing()]);
    await tester.tap(_bubble);
    await tester.pumpAndSettle();
    expect(find.textContaining('is ready to hand over.'), findsOneWidget);
    expect(find.textContaining('still owes'), findsNothing);
  });

  testWidgets('dragged to the right it goes to the right edge, above the +, '
      'and is kept', (tester) async {
    await _pump(tester, orders: [_ready()]);
    await tester.drag(_bubble, const Offset(300, -40));
    await tester.pumpAndSettle();
    final at = tester.getTopLeft(_bubble);
    expect(at.dx, _size.width - AssistantBubble.margin - AssistantBubble.size);
    // Never over the + on the right.
    expect(
      at.dy,
      lessThanOrEqualTo(
        _size.height - 55 - AssistantBubble.gap - AssistantBubble.size - 68,
      ),
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(AssistantBubble.sideKey), isTrue);
  });

  testWidgets('not there while the keyboard is up', (tester) async {
    await _pump(tester, orders: [_ready()]);
    expect(_bubble, findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(_bubble, findsNothing);
  });

  test('every sentence in all three languages keeps its name and record', () {
    const who = Mention(kind: MentionKind.customer, label: 'Ravi');
    const what = Mention(kind: MentionKind.repair, label: 'Redmi Note 12');
    const m = ShopMessage(
      key: 'k',
      need: Need.readyRepair,
      rank: 0,
      act: NextAct.handOver,
      who: who,
      what: what,
    );
    for (final l10n in <AppLocalizations>[
      AppLocalizationsEn(),
      AppLocalizationsTa(),
      AppLocalizationsHi(),
    ]) {
      final parts = sentenceOf(l10n, m);
      final taps = [
        for (final p in parts)
          if (p is Tap) p.mention.label,
      ];
      expect(taps, containsAll(['Ravi', 'Redmi Note 12']));
      expect(plainSentence(parts), isNot(contains('\u0001')));
    }
    expect(
      plainSentence(sentenceOf(AppLocalizationsEn(), m)),
      "Ravi's Redmi Note 12 is ready to hand over.",
    );
  });

  test('one more customer or seller is said in the singular (R-127)', () {
    final en = AppLocalizationsEn();
    String say(Need need, int count) => plainSentence(
      sentenceOf(
        en,
        ShopMessage(
          key: 'k',
          need: need,
          rank: 0,
          act: NextAct.open,
          count: count,
          amount: 500,
        ),
      ),
    );
    expect(say(Need.moreCustomersOwe, 1), '1 more customer owes ₹500.');
    expect(say(Need.moreCustomersOwe, 2), '2 more customers owe ₹500 in all.');
    expect(say(Need.moreSellersOwed, 1), 'You owe 1 more seller ₹500.');
    expect(say(Need.moreSellersOwed, 2), 'You owe 2 more sellers ₹500 in all.');
    for (final l10n in <AppLocalizations>[
      AppLocalizationsTa(),
      AppLocalizationsHi(),
    ]) {
      expect(l10n.asstOwesMoreOne('₹500'), contains('₹500'));
      expect(l10n.asstSellersMoreOne('₹500'), contains('₹500'));
    }
  });

  test('pay that the advances already cover: no amount and Open, not Pay '
      '(R-124)', () {
    final en = AppLocalizationsEn();
    final m = shopMessages(
      now: DateTime(2026, 12, 22, 18),
      isAdmin: true,
      pay: const [
        PayDue(uid: 'u1', name: 'Puagl', year: 2026, month: 11, amount: -500),
      ],
    ).single;
    expect(actLabel(en, m.act), en.asstOpen);
    expect(plainSentence(sentenceOf(en, m)), isNot(contains('₹')));
  });

  testWidgets("staff who see costs get no today's profit: it is the "
      "owner's, on Reports (R-126)", (tester) async {
    final done = ServiceOrder(
      id: 'd1',
      orderNumber: 'RO-9',
      customerName: 'Ravi',
      customerPhone: '9876543210',
      status: 'Completed',
      finalPrice: 1500,
      completedAt: DateTime.now(),
    );
    await _pump(tester, isAdmin: false, orders: [_ready(), done]);
    await tester.tap(_bubble);
    await tester.pumpAndSettle();
    expect(find.textContaining('is ready to hand over.'), findsOneWidget);
    expect(find.byKey(const Key('assistant-profit')), findsNothing);
  });

  testWidgets("the owner gets today's profit", (tester) async {
    final done = ServiceOrder(
      id: 'd1',
      orderNumber: 'RO-9',
      customerName: 'Ravi',
      customerPhone: '9876543210',
      status: 'Completed',
      finalPrice: 1500,
      completedAt: DateTime.now(),
    );
    await _pump(tester, orders: [_ready(), done]);
    // A tall screen, so the sheet builds every card, this one included.
    tester.view.physicalSize = const Size(400, 3000);
    await tester.pumpAndSettle();
    await tester.tap(_bubble);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assistant-profit')), findsOneWidget);
  });
}
