import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/rating_page.dart';
import 'package:fm_shop/data/rating_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/ui/widgets/page_buttons.dart';
import 'package:fm_shop/ui/screens/ratings/rating_button.dart';
import 'package:fm_shop/domain/ratings/rating.dart';
import 'package:fm_shop/domain/ratings/rating_parts.dart';
import 'package:fm_shop/domain/ratings/rating_rewards.dart' show walletFor;
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/ratings/rate_screen.dart';
import 'package:fm_shop/ui/screens/ratings/ratings_screen.dart';
import 'package:fm_shop/ui/screens/ratings/reward_wallet_screen.dart';
import 'package:fm_shop/ui/screens/ratings/reward_wallets.dart';

ServiceOrder _order(
  String id, {
  String status = 'Completed',
  String technician = '',
  String technicianUid = '',
}) => ServiceOrder(
  id: id,
  technician: technician,
  technicianUid: technicianUid,
  orderNumber: 'SO-$id',
  customerName: 'Ravi Kumar',
  customerPhone: '9876543210',
  brand: 'Apple',
  model: 'iPhone 11',
  status: status,
);

Widget _app(
  Widget child,
  InMemoryRatingStore store, {
  ServiceRepository? jobs,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider<RatingRepository>.value(value: store),
    Provider<PublicRatings>.value(value: store.public),
    if (jobs != null)
      ChangeNotifierProvider<ServiceRepository>.value(value: jobs),
  ],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);

/// A rating store whose payments made have not been read yet (no internet,
/// a slow start).
class _PayoutsNotRead extends InMemoryRatingStore {
  _PayoutsNotRead() : super(shopId: 's1');

  @override
  bool get payoutsRead => false;
}

/// Jobs where only [near] are in the live list; the rest come from
/// [fetchById], which counts how often it is asked.
class _FarJobs extends InMemoryServiceStore {
  _FarJobs(List<ServiceOrder> all, this.near) : super(seed: all);
  final Set<String> near;
  final fetched = <String>[];

  @override
  ServiceOrder? byId(String id) =>
      near.contains(id) || fetched.contains(id) ? super.byId(id) : null;

  @override
  Future<ServiceOrder?> fetchById(String id) async {
    fetched.add(id);
    notifyListeners();
    return super.byId(id);
  }
}

/// Jobs not in the live list; the first [fetchById] fails, as with no
/// internet, and later ones find the job.
class _FlakyJobs extends InMemoryServiceStore {
  _FlakyJobs(List<ServiceOrder> all) : super(seed: all);
  final asked = <String>[];
  final _got = <String>{};

  @override
  ServiceOrder? byId(String id) => _got.contains(id) ? super.byId(id) : null;

  @override
  Future<ServiceOrder?> fetchById(String id) async {
    asked.add(id);
    if (asked.length == 1) throw StateError('no internet');
    _got.add(id);
    notifyListeners();
    return super.byId(id);
  }

  /// Something else changed: the page builds again.
  void poke() => notifyListeners();
}

/// The rating page's address and whether it answers, without the internet.
class _Host implements RatingPageHost {
  _Host(this.state);
  final RatingPageState state;
  final asked = <String>[];
  @override
  String? get projectId => 'demo-shop';
  @override
  Future<RatingPageState> check(String address) async {
    asked.add(address);
    return state;
  }
}

/// Past the parts, to the rating for everything.
Future<void> _toTheLast(WidgetTester tester) async {
  while (find.byKey(const Key('rate-skip')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const Key('rate-skip')));
    await tester.pumpAndSettle();
  }
}

Sale _sale(String id, {String soldBy = '', bool waiting = false}) => Sale(
  id: id,
  invoiceNumber: 'INV-$id',
  customerName: 'Priya S',
  customerPhone: '9123456780',
  status: SaleStatus.completed,
  soldBy: soldBy,
  pendingCompletion: waiting,
  items: const [
    SaleItem(description: 'Honor X9b (356789012345678)', unitPrice: 24000),
  ],
);

void main() {
  group('where a rating link points', () {
    test("the shop's own address first, else the project's free one", () {
      expect(
        ratingAddress(shopAddress: ' https://shop.in ', projectId: 'p1'),
        'https://shop.in',
      );
      expect(
        ratingAddress(shopAddress: '', projectId: 'p1'),
        'https://p1.web.app/',
      );
      expect(ratingAddress(shopAddress: '', projectId: null), isNull);
      expect(
        ratingLink(defaultRatingAddress('p1'), 'tok').toString(),
        'https://p1.web.app/rate/tok',
      );
    });

    test('an answer to a rating that does not exist is "not found", never '
        '"already rated"', () async {
      final store = InMemoryRatingStore();
      expect(await store.answer('nope', 5, ''), RatingRefusal.notFound);
    });
  });

  group('the shop asks', () {
    test('one link per job: asking twice gives the same token', () async {
      final store = InMemoryRatingStore(shopId: 's1');
      final first = await store.requestFor(_order('o1'), shopName: 'FM');
      final second = await store.requestFor(_order('o1'), shopName: 'FM');
      expect(second.token, first.token);
      expect(store.ratings, hasLength(1));
    });

    test('a job still on the bench cannot be asked', () async {
      final store = InMemoryRatingStore(shopId: 's1');
      expect(
        () => store.requestFor(
          _order('o1', status: 'In Progress'),
          shopName: 'FM',
        ),
        throwsA(isA<RatingNotAllowed>()),
      );
    });

    test("a shop sees only its own ratings", () async {
      final other = ratingRequestFor(
        order: _order('x'),
        shopId: 'other-shop',
        shopName: 'Other',
        now: DateTime(2026),
      );
      final store = InMemoryRatingStore(shopId: 's1', seed: [other]);
      expect(store.ratings, isEmpty);
    });
  });

  group('the customer answers', () {
    testWidgets('picks stars, writes a comment, and is thanked', (
      tester,
    ) async {
      final store = InMemoryRatingStore(shopId: 's1');
      final r = await store.requestFor(
        _order('o1'),
        shopName: 'French Mobiles',
      );
      await tester.pumpWidget(_app(RateScreen(token: r.token), store));
      await tester.pumpAndSettle();

      expect(find.text('French Mobiles'), findsOneWidget);
      await _toTheLast(tester);
      expect(find.text('How did we do?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('star-4')));
      await tester.enterText(find.byKey(const Key('rate-comment')), 'Quick');
      await tester.tap(find.byKey(const Key('rate-send')));
      await tester.pumpAndSettle();

      expect(
        find.text('Thank you. Your rating has been sent.'),
        findsOneWidget,
      );
      final saved = await store.fetch(r.token);
      expect(saved!.stars, 4);
      expect(saved.comment, 'Quick');
      // Every part was skipped: nothing is made up for them.
      expect(saved.partStars, isEmpty);
      expect(saved.picked, isEmpty);
    });

    testWidgets('part by part: the answers follow the stars, a change of '
        'stars drops the old ones, and all of it is saved', (tester) async {
      final store = InMemoryRatingStore(shopId: 's1');
      final r = await store.requestFor(_order('o1'), shopName: 'FM');
      await tester.pumpWidget(_app(RateScreen(token: r.token), store));
      await tester.pumpAndSettle();
      Future<void> tap(String key) async {
        await tester.ensureVisible(find.byKey(Key(key)));
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
      }

      expect(find.text('The person who helped you'), findsOneWidget);
      // No stars yet: Next waits.
      final next = find.byKey(const Key('rate-next'));
      expect(tester.widget<FilledButton>(next).onPressed, isNull);
      await tap('star-5');
      expect(find.text('What did you like?'), findsOneWidget);
      expect(find.text('Not polite'), findsNothing);
      await tap('rate-say-who/high/@friendly');
      await tap('rate-next');

      expect(find.text('The repair'), findsOneWidget);
      await tap('star-1');
      expect(find.text('What went wrong?'), findsOneWidget);
      await tap('rate-say-repair/low/@notfixed');
      await tap('star-4');
      expect(find.text('Problem not fixed'), findsNothing);
      await tap('rate-next');

      await tap('star-2');
      await tap('rate-say-time/low/@slow');
      // Back to the first part by its picture: what was said is still there.
      await tap('rate-step-0');
      expect(find.text('The person who helped you'), findsOneWidget);
      await tap('rate-next');
      await tap('rate-next');
      await tap('rate-next');

      await tap('star-4');
      await tap('rate-send');
      final saved = (await store.fetch(r.token))!;
      expect(saved.stars, 4);
      expect(saved.partStars, {
        RatingPart.who: 5,
        RatingPart.repair: 4,
        RatingPart.time: 2,
      });
      expect(saved.picked, ['who/high/@friendly', 'time/low/@slow']);
    });

    testWidgets("the phone's Back goes back one part", (tester) async {
      final store = InMemoryRatingStore(shopId: 's1');
      final r = await store.requestFor(_order('o1'), shopName: 'FM');
      await tester.pumpWidget(_app(RateScreen(token: r.token), store));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rate-skip')));
      await tester.pumpAndSettle();
      expect(find.text('The repair'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('The person who helped you'), findsOneWidget);
    });

    testWidgets("a bill's rating asks about what was bought, with the shop's "
        'own answers as typed', (tester) async {
      final store = InMemoryRatingStore(shopId: 's1');
      final r = await store.requestForSale(
        _sale('1'),
        shopName: 'FM',
        choices: ['sale/low/Box was open', 'time/high/@goodprice'],
      );
      await tester.pumpWidget(_app(RateScreen(token: r.token), store));
      await tester.pumpAndSettle();
      expect(find.text('Rate us'), findsOneWidget);
      // The name on the bill's first line, never the IMEI typed in it.
      expect(find.text('Honor X9b, Bill INV-1'), findsOneWidget);
      await tester.tap(find.byKey(const Key('star-5')));
      await tester.pumpAndSettle();
      // The shop took these off: stars only.
      expect(find.text('What did you like?'), findsNothing);
      await tester.tap(find.byKey(const Key('rate-next')));
      await tester.pumpAndSettle();
      expect(find.text('What you bought'), findsOneWidget);
      await tester.tap(find.byKey(const Key('star-2')));
      await tester.pumpAndSettle();
      expect(find.text('Box was open'), findsOneWidget);
    });

    for (final lang in ['en', 'ta', 'hi']) {
      testWidgets('every part fits a small phone in $lang', (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final store = InMemoryRatingStore(shopId: 's1');
        final r = await store.requestFor(_order('o1'), shopName: 'FM');
        await tester.pumpWidget(_app(RateScreen(token: r.token), store));
        await tester.pumpAndSettle();
        // The customer picks the language here.
        await tester.tap(find.byKey(Key('rate-lang-$lang')));
        await tester.pumpAndSettle();
        for (var i = 0; i < 3; i++) {
          await tester.tap(find.byKey(const Key('star-1')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(const Key('rate-next')));
          await tester.pumpAndSettle();
        }
        expect(
          find.text(switch (lang) {
            'ta' => 'மதிப்பீட்டை அனுப்பு',
            'hi' => 'रेटिंग भेजें',
            _ => 'Send rating',
          }),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('sending with no stars says to pick them', (tester) async {
      final store = InMemoryRatingStore(shopId: 's1');
      final r = await store.requestFor(_order('o1'), shopName: 'FM');
      await tester.pumpWidget(_app(RateScreen(token: r.token), store));
      await tester.pumpAndSettle();
      await _toTheLast(tester);
      await tester.tap(find.byKey(const Key('rate-send')));
      await tester.pumpAndSettle();
      expect(find.text('Tap the stars to choose a rating.'), findsOneWidget);
      expect((await store.fetch(r.token))!.answered, isFalse);
    });

    testWidgets('an answered job shows that, not the form', (tester) async {
      final store = InMemoryRatingStore(shopId: 's1');
      final r = await store.requestFor(_order('o1'), shopName: 'FM');
      await store.answer(r.token, 5, '');
      await tester.pumpWidget(_app(RateScreen(token: r.token), store));
      await tester.pumpAndSettle();
      expect(
        find.text('This job has already been rated. Thank you.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('rate-send')), findsNothing);
    });

    testWidgets('a link that leads nowhere says so', (tester) async {
      final store = InMemoryRatingStore(shopId: 's1');
      await tester.pumpWidget(_app(const RateScreen(token: 'nope'), store));
      await tester.pumpAndSettle();
      expect(find.textContaining('not valid'), findsOneWidget);
    });
  });

  group('the admin reads', () {
    testWidgets('nothing yet says how to get one', (tester) async {
      final store = InMemoryRatingStore(shopId: 's1');
      await tester.pumpWidget(_app(const RatingsScreen(), store));
      expect(find.textContaining('No ratings yet'), findsOneWidget);
    });

    testWidgets('average over answers only, with how many answered', (
      tester,
    ) async {
      final store = InMemoryRatingStore(shopId: 's1');
      final a = await store.requestFor(_order('o1'), shopName: 'FM');
      final b = await store.requestFor(_order('o2'), shopName: 'FM');
      await store.requestFor(_order('o3'), shopName: 'FM');
      await store.answer(a.token, 5, 'Great');
      await store.answer(b.token, 4, '');
      await tester.pumpWidget(_app(const RatingsScreen(), store));
      expect(find.text('4.5'), findsOneWidget);
      // A star icon, not a star character typed into the text.
      expect(find.byIcon(SolarIconsBold.star), findsWidgets);
      expect(find.textContaining('★'), findsNothing);
      expect(find.text('2 of 3 answered'), findsOneWidget);
      expect(find.text('Great'), findsOneWidget);
      expect(find.text('Waiting for the customer'), findsOneWidget);
    });
  });

  group('ratings per technician', () {
    Future<InMemoryRatingStore> rated() async {
      final store = InMemoryRatingStore(shopId: 's1');
      final a = await store.requestFor(
        _order('o1', technician: 'Kumar', technicianUid: 'u1'),
        shopName: 'FM',
      );
      final b = await store.requestFor(
        _order('o2', technician: 'Selvi'),
        shopName: 'FM',
      );
      final c = await store.requestFor(_order('o3'), shopName: 'FM');
      await store.answer(a.token, 5, 'Kumar fixed it fast');
      await store.answer(b.token, 3, 'Selvi took two days');
      await store.answer(c.token, 4, 'Nobody named');
      return store;
    }

    final jobs = [
      _order('o1', technician: 'Kumar', technicianUid: 'u1'),
      _order('o2', technician: 'Selvi'),
      _order('o3'),
    ];

    testWidgets('each technician has their own average, and a tap shows '
        'only theirs', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = await rated();
      await tester.pumpWidget(
        _app(
          const RatingsScreen(),
          store,
          jobs: InMemoryServiceStore(seed: jobs),
        ),
      );
      await tester.pump();
      expect(find.text('By person'), findsOneWidget);
      // Nobody rated the parts: no card for them.
      expect(find.byKey(const Key('ratings-parts')), findsNothing);
      expect(find.byKey(const Key('tech-uid:u1')), findsOneWidget);
      expect(find.byKey(const Key('tech-name:selvi')), findsOneWidget);
      expect(find.byKey(const Key('tech-none')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('tech-none')),
          matching: find.text('No technician named'),
        ),
        findsOneWidget,
      );
      // Each rating says who did the job.
      expect(
        find.textContaining('Technician: Kumar', findRichText: true),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('tech-name:selvi')));
      await tester.pump();
      expect(find.text('Ratings for Selvi'), findsOneWidget);
      // The big average is Selvi's alone now.
      expect(
        tester.widget<Text>(find.byKey(const Key('ratings-average'))).data,
        '3.0',
      );
      expect(find.textContaining('Selvi took two days'), findsOneWidget);
      expect(find.textContaining('Kumar fixed it fast'), findsNothing);

      await tester.tap(find.byKey(const Key('tech-all')));
      await tester.pump();
      expect(find.text('Ratings for Selvi'), findsNothing);
      expect(find.textContaining('Kumar fixed it fast'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('ratings-average'))).data,
        '4.0',
      );
    });

    testWidgets('an older job is fetched once, then counted under its '
        'technician', (tester) async {
      final store = await rated();
      final far = _FarJobs(jobs, {'o2', 'o3'});
      await tester.pumpWidget(_app(const RatingsScreen(), store, jobs: far));
      await tester.pump();
      await tester.pump();
      expect(far.fetched, ['o1']);
      expect(find.byKey(const Key('tech-uid:u1')), findsOneWidget);
      // Rebuilding does not ask again.
      await tester.tap(find.byKey(const Key('tech-uid:u1')));
      await tester.pump();
      await tester.pump();
      expect(far.fetched, ['o1']);
      expect(find.text('Ratings for Kumar'), findsOneWidget);
    });

    testWidgets('an older job that could not be fetched is asked for again, '
        'not left earning for nobody until a restart (R-135)', (tester) async {
      final kumar = _order('o1', technician: 'Kumar', technicianUid: 'u1');
      final store = InMemoryRatingStore(shopId: 's1');
      final settings = InMemorySettingsStore();
      await settings.setRatingRewards([0, 0, 0, 20, 50]);
      final a = await store.requestFor(kumar, shopName: 'FM');
      await store.answer(a.token, 5, '');
      final far = _FlakyJobs([kumar]);
      await tester.pumpWidget(
        ChangeNotifierProvider<SettingsRepository>.value(
          value: settings,
          child: _app(
            Builder(
              builder: (context) {
                final data = RewardData.of(context);
                final earned = data == null
                    ? 0
                    : walletFor('uid:u1', data.wallets).earned;
                return Text('earned $earned');
              },
            ),
            store,
            jobs: far,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(far.asked, ['o1']);
      expect(find.text('earned 0'), findsOneWidget);

      far.poke();
      await tester.pump();
      await tester.pump();
      expect(far.asked, ['o1', 'o1']);
      expect(find.text('earned 50'), findsOneWidget);
    });

    testWidgets('which part is weak, and why; the repair stars count for the '
        'technician, the help stars for the salesperson', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = InMemoryRatingStore(shopId: 's1');
      final a = await store.requestFor(jobs[0], shopName: 'FM');
      final b = await store.requestForSale(
        _sale('1', soldBy: 'Suresh'),
        shopName: 'FM',
      );
      await store.answer(
        a.token,
        3,
        '',
        partStars: {RatingPart.repair: 5, RatingPart.time: 1},
        picked: ['time/low/@slow'],
      );
      await store.answer(
        b.token,
        5,
        '',
        partStars: {RatingPart.who: 4, RatingPart.time: 2},
        picked: ['time/low/@slow', 'time/low/@costly'],
      );
      await tester.pumpWidget(
        ChangeNotifierProvider<SalesRepository>.value(
          value: InMemorySalesStore(
            seed: [_sale('1', soldBy: 'Suresh')],
            stock: InMemorySecondHandStore(),
            products: InMemoryProductStore(),
            customers: InMemoryCustomerStore(),
          ),
          child: _app(
            const RatingsScreen(),
            store,
            jobs: InMemoryServiceStore(seed: jobs),
          ),
        ),
      );
      await tester.pump();
      Finder inside(String key, String text) =>
          find.descendant(of: find.byKey(Key(key)), matching: find.text(text));
      expect(inside('rating-part-time', '1.5'), findsOneWidget);
      expect(inside('rating-part-time', 'Took too long · 2'), findsOneWidget);
      expect(inside('rating-part-time', 'Price too high · 1'), findsOneWidget);
      expect(inside('rating-part-repair', '5.0'), findsOneWidget);
      expect(inside('tech-uid:u1', '5.0'), findsOneWidget);
      expect(inside('tech-name:suresh', '4.0'), findsOneWidget);
      expect(
        inside('tech-name:suresh', 'Sales · 1 of 1 answered'),
        findsOneWidget,
      );
    });

    testWidgets('no technician on any job: no per-technician card', (
      tester,
    ) async {
      final store = InMemoryRatingStore(shopId: 's1');
      final a = await store.requestFor(_order('o3'), shopName: 'FM');
      await store.answer(a.token, 4, '');
      await tester.pumpWidget(
        _app(
          const RatingsScreen(),
          store,
          jobs: InMemoryServiceStore(seed: [_order('o3')]),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('ratings-by-technician')), findsNothing);
    });
  });

  test('only a finished bill is rated, once', () async {
    final store = InMemoryRatingStore();
    expect(
      () => store.requestForSale(_sale('1', waiting: true), shopName: 'FM'),
      throwsA(isA<SaleRatingNotAllowed>()),
    );
    expect(
      () => store.requestForSale(
        _sale('1').copyWith(status: SaleStatus.cancelled),
        shopName: 'FM',
      ),
      throwsA(isA<SaleRatingNotAllowed>()),
    );
    final first = await store.requestForSale(_sale('1'), shopName: 'FM');
    final again = await store.requestForSale(_sale('1'), shopName: 'FM');
    expect(again.token, first.token);
  });

  group('the button on a service order', () {
    Future<void> pump(
      WidgetTester tester,
      InMemoryRatingStore store,
      InMemorySettingsStore settings,
      ServiceOrder order, {
      RatingPageHost? host,
    }) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthState>.value(value: auth),
            ChangeNotifierProvider<SettingsRepository>.value(value: settings),
            if (host != null) Provider<RatingPageHost>.value(value: host),
          ],
          child: _app(RatingButton(order: order), store),
        ),
      );
    }

    Future<void> choose(WidgetTester tester, String way) async {
      await tester.tap(find.byKey(const Key('ask-rating')));
      await tester.pumpAndSettle();
      expect(find.text('How should the customer rate?'), findsOneWidget);
      await tester.tap(find.byKey(Key(way)));
      await tester.pumpAndSettle();
    }

    testWidgets('the customer rates on this phone: no set-up, and "Done" '
        'hands it back (owner: an easier way)', (tester) async {
      final store = InMemoryRatingStore();
      await pump(tester, store, InMemorySettingsStore(), _order('o1'));
      await choose(tester, 'rate-here');
      await _toTheLast(tester);
      expect(find.text('How did we do?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('star-5')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rate-send')));
      await tester.pumpAndSettle();
      expect(
        find.text('Thank you. Your rating has been sent.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('rate-done')));
      await tester.pumpAndSettle();
      expect(find.text('How did we do?'), findsNothing);
      expect(store.ratings.single.stars, 5);
      expect(find.text('Customer rated 5 of 5'), findsOneWidget);
    });

    testWidgets('no link goes out while the rating page is not published', (
      tester,
    ) async {
      final store = InMemoryRatingStore();
      final host = _Host(RatingPageState.notPublished);
      await pump(
        tester,
        store,
        InMemorySettingsStore(),
        _order('o1'),
        host: host,
      );
      await choose(tester, 'rate-link');
      expect(host.asked, ['https://demo-shop.web.app/']);
      expect(find.textContaining('not set up yet'), findsOneWidget);
      expect(store.ratings, isEmpty);
    });

    testWidgets('a bill with no phone number: the link is copied, not sent to '
        'nobody', (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final store = InMemoryRatingStore();
      final settings = InMemorySettingsStore();
      await settings.setPublicWebAddress('https://shop.example');
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthState>.value(value: auth),
            ChangeNotifierProvider<SettingsRepository>.value(value: settings),
          ],
          child: _app(
            RatingButton.sale(sale: _sale('1').copyWith(customerPhone: '')),
            store,
          ),
        ),
      );
      await choose(tester, 'rate-link');
      expect(store.ratings.single.saleId, '1');
      expect(copied.single, contains(store.ratings.single.token));
    });

    testWidgets("the shop's own web address is used as it is: no check, "
        'the request is made', (tester) async {
      final store = InMemoryRatingStore();
      final host = _Host(RatingPageState.notPublished);
      final settings = InMemorySettingsStore();
      await settings.setPublicWebAddress('https://shop.example');
      await pump(tester, store, settings, _order('o1'), host: host);
      await choose(tester, 'rate-link');
      expect(host.asked, isEmpty);
      expect(store.ratings, hasLength(1));
    });

    testWidgets('no internet says so, and sends nothing', (tester) async {
      final store = InMemoryRatingStore();
      await pump(
        tester,
        store,
        InMemorySettingsStore(),
        _order('o1'),
        host: _Host(RatingPageState.unreachable),
      );
      await choose(tester, 'rate-link');
      expect(find.textContaining('No internet'), findsOneWidget);
      expect(store.ratings, isEmpty);
    });

    testWidgets('is not offered while the phone is on the bench', (
      tester,
    ) async {
      await pump(
        tester,
        InMemoryRatingStore(),
        InMemorySettingsStore(),
        _order('o1', status: 'In Progress'),
      );
      expect(find.byKey(const Key('ask-rating')), findsNothing);
    });

    testWidgets('with no web address and no Firebase project, says what to '
        'set and asks nothing', (tester) async {
      final store = InMemoryRatingStore();
      await pump(tester, store, InMemorySettingsStore(), _order('o1'));
      await choose(tester, 'rate-link');
      expect(find.textContaining('public web address'), findsOneWidget);
      expect(store.ratings, isEmpty);
    });

    testWidgets('an answered job shows the stars instead', (tester) async {
      final store = InMemoryRatingStore();
      final r = await store.requestFor(_order('o1'), shopName: 'FM');
      await store.answer(r.token, 4, '');
      await pump(tester, store, InMemorySettingsStore(), _order('o1'));
      expect(find.text('Customer rated 4 of 5'), findsOneWidget);
    });
  });

  // Owner, 2026-12-22: rewards per star for the technician or the seller.
  group('rating rewards', () {
    testWidgets('the owner sees what each technician '
        'earned, and pays it out as a staff reward expense', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final kumar = _order('o1', technician: 'Kumar', technicianUid: 'u1');
      final store = InMemoryRatingStore(shopId: 's1');
      final settings = InMemorySettingsStore();
      await settings.setRatingRewards([0, 0, 0, 20, 50]);
      final a = await store.requestFor(kumar, shopName: 'FM');
      await store.answer(a.token, 5, '');
      final expenses = InMemoryExpenseStore(seed: const []);
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthState>.value(value: auth),
            ChangeNotifierProvider<SettingsRepository>.value(value: settings),
            ChangeNotifierProvider<ExpenseRepository>.value(value: expenses),
          ],
          child: _app(
            const RatingsScreen(),
            store,
            jobs: InMemoryServiceStore(seed: [kumar]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      String sums() => tester
          .widget<Text>(find.byKey(const Key('reward-sums-uid:u1')))
          .data!;
      expect(sums(), 'To pay ₹50 · Paid ₹0 · Earned ₹50');

      await tester.tap(find.byKey(const Key('reward-pay-uid:u1')));
      await tester.pumpAndSettle();
      // Empty, with "All ₹50" under it; how it is paid is tapped (owner,
      // 2026-12-24).
      String typed() => tester
          .widget<TextField>(find.byKey(const Key('reward-amount')))
          .controller!
          .text;
      expect(typed(), '');
      await tester.tap(find.byKey(const Key('reward-fill')));
      await tester.pumpAndSettle();
      expect(typed(), '50');
      await tester.tap(find.byKey(const Key('reward-method-Cash')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reward-pay')));
      await tester.pumpAndSettle();
      expect(store.payouts.single.amount, 50);
      expect(store.payouts.single.staffKey, 'uid:u1');
      expect(expenses.expenses.single.kind, 'Staff reward');
      expect(expenses.expenses.single.amount, 50);
      expect(sums(), 'To pay ₹0 · Paid ₹50 · Earned ₹50');

      // Undo takes back the payment and its expense.
      await tester.tap(find.byKey(const Key('reward-pay-uid:u1')));
      await tester.pumpAndSettle();
      final id = store.payouts.single.id;
      await tester.tap(find.byKey(Key('reward-undo-$id')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reward-undo-yes')));
      await tester.pumpAndSettle();
      expect(store.payouts, isEmpty);
      expect(expenses.expenses, isEmpty);
      expect(sums(), 'To pay ₹50 · Paid ₹0 · Earned ₹50');
    });

    testWidgets('until the payments made are read, paid and due are "–" and '
        'Pay waits (flow review 34)', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final kumar = _order('o1', technician: 'Kumar', technicianUid: 'u1');
      final store = _PayoutsNotRead();
      final settings = InMemorySettingsStore();
      await settings.setRatingRewards([0, 0, 0, 20, 50]);
      final a = await store.requestFor(kumar, shopName: 'FM');
      await store.answer(a.token, 5, '');
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthState>.value(value: auth),
            ChangeNotifierProvider<SettingsRepository>.value(value: settings),
          ],
          child: _app(
            const RatingsScreen(),
            store,
            jobs: InMemoryServiceStore(seed: [kumar]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('reward-sums-uid:u1'))).data,
        'To pay – · Paid – · Earned ₹50',
      );
      expect(
        tester
            .widget<PayButton>(find.byKey(const Key('reward-pay-uid:u1')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('with no amounts set, the page says how to set them up', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final kumar = _order('o1', technician: 'Kumar', technicianUid: 'u1');
      final store = InMemoryRatingStore(shopId: 's1');
      final a = await store.requestFor(kumar, shopName: 'FM');
      await store.answer(a.token, 5, '');
      await tester.pumpWidget(
        ChangeNotifierProvider<SettingsRepository>.value(
          value: InMemorySettingsStore(),
          child: _app(
            const RatingsScreen(),
            store,
            jobs: InMemoryServiceStore(seed: [kumar]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('rewards-off')), findsOneWidget);
      expect(find.byKey(const Key('ratings-rewards')), findsNothing);
    });

    Future<(InMemoryRatingStore, InMemoryExpenseStore)> wallet(
      WidgetTester tester,
      Widget page, {
      Role role = Role.admin,
      String uid = '',
    }) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: role);
      final who = uid.isEmpty ? auth.user!.uid : uid;
      final job = _order('o1', technician: 'Kumar', technicianUid: who);
      final bill = _sale('1').copyWith(soldBy: 'Kumar', soldByUid: who);
      final other = _order('o2', technician: 'Selvi', technicianUid: 'u2');
      final store = InMemoryRatingStore(shopId: 's1');
      final settings = InMemorySettingsStore();
      await settings.setRatingRewards([0, 0, 0, 20, 50]);
      final a = await store.requestFor(job, shopName: 'FM');
      await store.answer(a.token, 5, 'Good work');
      final b = await store.requestForSale(bill, shopName: 'FM');
      await store.answer(b.token, 4, '');
      final c = await store.requestFor(other, shopName: 'FM');
      await store.answer(c.token, 5, '');
      final expenses = InMemoryExpenseStore(seed: const []);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthState>.value(value: auth),
            ChangeNotifierProvider<SettingsRepository>.value(value: settings),
            ChangeNotifierProvider<ExpenseRepository>.value(value: expenses),
            ChangeNotifierProvider<SalesRepository>.value(
              value: InMemorySalesStore(
                seed: [bill],
                stock: InMemorySecondHandStore(),
                products: InMemoryProductStore(),
                customers: InMemoryCustomerStore(),
              ),
            ),
          ],
          child: _app(
            page,
            store,
            jobs: InMemoryServiceStore(seed: [job, other]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (store, expenses);
    }

    String words(WidgetTester tester, String key) => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(Text),
            matchRoot: true,
          ),
        )
        .data!;

    testWidgets("a person's wallet: repairs and bills together, and Pay moves "
        'the big number', (tester) async {
      final (store, expenses) = await wallet(
        tester,
        const RewardWalletScreen(who: 'uid:u1'),
        uid: 'u1',
      );
      expect(words(tester, 'wallet-name'), 'Kumar');
      expect(words(tester, 'wallet-due'), '₹70');
      expect(find.text('Earned ₹70'), findsOneWidget);
      expect(find.text('Paid ₹0'), findsOneWidget);
      expect(find.text('+ ₹50'), findsOneWidget);
      expect(find.text('+ ₹20'), findsOneWidget);
      await tester.tap(find.byKey(const Key('wallet-pay')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('reward-amount')), '30');
      await tester.tap(find.byKey(const Key('reward-method-Cash')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reward-pay')));
      await tester.pumpAndSettle();
      expect(words(tester, 'wallet-due'), '₹40');
      expect(find.text('Paid ₹30'), findsOneWidget);
      expect(
        find.byKey(Key('wallet-payment-${store.payouts.single.id}')),
        findsOneWidget,
      );
      expect(expenses.expenses.single.amount, 30);
    });

    testWidgets('My wallet: only their own money, no Pay, and nothing about '
        'the customer', (tester) async {
      await wallet(tester, const RewardWalletScreen.mine(), role: Role.staff);
      expect(words(tester, 'wallet-due'), '₹70');
      expect(find.textContaining('+ ₹'), findsNWidgets(2));
      expect(find.byKey(const Key('wallet-pay')), findsNothing);
      expect(find.textContaining('Ravi'), findsNothing);
      expect(find.textContaining('Good work'), findsNothing);
    });
  });
}
