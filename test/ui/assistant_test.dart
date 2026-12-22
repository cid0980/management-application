// THE ASSISTANT BUTTON AND ITS MESSAGES, ON SCREEN
//
// `shop_messages_test.dart` holds the rules and their numbers down. This
// holds down what only a widget can get wrong: the button starts bottom
// left with the count on it, moves and stays where it was put, keeps out of
// the keyboard's way, and its sheet's names open the person's small sheet.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/enquiry_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/assistant/shop_messages.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/l10n/app_localizations_en.dart';
import 'package:fm_shop/l10n/app_localizations_hi.dart';
import 'package:fm_shop/l10n/app_localizations_ta.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:fm_shop/ui/widgets/assistant/assistant_bubble.dart';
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
  final stock = InMemorySecondHandStore(seed: const []);
  final service = InMemoryServiceStore(seed: orders);
  final sales = InMemorySalesStore(
    seed: const [],
    stock: stock,
    products: products,
    customers: customers,
  );
  final enquiries = InMemoryEnquiryStore(seed: const []);
  for (final d in [auth, customers, products, stock, service, sales, enquiries]) {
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
            Positioned.fill(
              child: AssistantBubble(barRoom: 55, plusRoom: 68),
            ),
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

  testWidgets('a tap shows the messages; a name opens their small sheet', (
    tester,
  ) async {
    await _pump(tester, orders: [_ready(), _owing()]);
    await tester.tap(_bubble);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assistant-sheet')), findsOneWidget);
    expect(find.textContaining('is ready to hand over.'), findsOneWidget);
    expect(find.textContaining('still owes ₹1,200'), findsOneWidget);
    expect(find.byKey(const Key('assistant-act-ready-r1')), findsOneWidget);
    expect(find.text('Hand over'), findsOneWidget);
    expect(find.text('Collect'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('assistant-tap-ready-r1-customer')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assistant-person')), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    // What Ravi owes, with Collect, from the same records as Due payments.
    expect(find.text('Owes you ₹1,200'), findsOneWidget);
    expect(find.byKey(const Key('assistant-person-collect')), findsOneWidget);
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
    expect(
      at.dx,
      _size.width - AssistantBubble.margin - AssistantBubble.size,
    );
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
      final taps = [for (final p in parts) if (p is Tap) p.mention.label];
      expect(taps, containsAll(['Ravi', 'Redmi Note 12']));
      expect(plainSentence(parts), isNot(contains('\u0001')));
    }
    expect(
      plainSentence(sentenceOf(AppLocalizationsEn(), m)),
      "Ravi's Redmi Note 12 is ready to hand over.",
    );
  });
}
