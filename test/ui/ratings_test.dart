import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/rating_page.dart';
import 'package:fm_shop/data/rating_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/ui/screens/ratings/rating_button.dart';
import 'package:fm_shop/domain/ratings/rating.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/ratings/rate_screen.dart';
import 'package:fm_shop/ui/screens/ratings/ratings_screen.dart';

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
    });

    testWidgets('sending with no stars says to pick them', (tester) async {
      final store = InMemoryRatingStore(shopId: 's1');
      final r = await store.requestFor(_order('o1'), shopName: 'FM');
      await tester.pumpWidget(_app(RateScreen(token: r.token), store));
      await tester.pumpAndSettle();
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
      expect(find.text('By technician'), findsOneWidget);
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

  // Owner, 2026-12-22: stars first, then optional questions and reasons;
  // and rewards per star for the staff member of the repair.
  group('the detailed rating', () {
    testWidgets('after the stars, yes/no questions and the reasons that fit '
        'the stars; all of it is saved', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = InMemoryRatingStore(shopId: 's1');
      final r = await store.requestFor(_order('o1'), shopName: 'FM');
      await tester.pumpWidget(_app(RateScreen(token: r.token), store));
      await tester.pumpAndSettle();
      // Before the stars: only the stars, the comment and Send.
      expect(find.byKey(const Key('rate-more')), findsNothing);

      await tester.tap(find.byKey(const Key('star-2')));
      await tester.pumpAndSettle();
      expect(find.text('Did you like the service?'), findsOneWidget);
      expect(find.text('What went wrong? Tap any.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('reason-late')));
      await tester.tap(find.byKey(const Key('q-service-no')));
      await tester.pumpAndSettle();

      // More stars: the reasons change to what was liked.
      await tester.tap(find.byKey(const Key('star-5')));
      await tester.pumpAndSettle();
      expect(find.text('What did you like? Tap any.'), findsOneWidget);
      expect(find.byKey(const Key('reason-late')), findsNothing);
      await tester.tap(find.byKey(const Key('reason-fast')));
      await tester.tap(find.byKey(const Key('q-service-yes')));
      await tester.tap(find.byKey(const Key('q-staff-yes')));
      await tester.pumpAndSettle();
      // Tapping the picked answer again clears it.
      await tester.tap(find.byKey(const Key('q-staff-yes')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('rate-send')));
      await tester.pumpAndSettle();
      expect(
        find.text('Thank you. Your rating has been sent.'),
        findsOneWidget,
      );
      final saved = (await store.fetch(r.token))!;
      expect(saved.stars, 5);
      expect(saved.answers, {'service': true});
      // "late" was picked under 2 stars and dropped with them.
      expect(saved.reasons, ['fast']);
    });

    testWidgets('the owner sees what customers said, what each technician '
        'earned, and pays it out as a staff reward expense', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final kumar = _order('o1', technician: 'Kumar', technicianUid: 'u1');
      final store = InMemoryRatingStore(shopId: 's1');
      final settings = InMemorySettingsStore();
      await settings.setRatingRewards([0, 0, 0, 20, 50]);
      final a = await store.requestFor(kumar, shopName: 'FM');
      await store.answer(
        a.token,
        5,
        '',
        answers: {'staff': true},
        reasons: ['friendly'],
      );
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
      expect(find.byKey(const Key('ratings-details')), findsOneWidget);
      expect(find.textContaining('Friendly staff'), findsWidgets);
      expect(find.text('100% said yes (1 of 1)'), findsOneWidget);
      String sums() => tester
          .widget<Text>(find.byKey(const Key('reward-sums-uid:u1')))
          .data!;
      expect(
        sums(),
        'Earned ₹50 from ratings. ₹0 paid, so ₹50 is still to give.',
      );

      await tester.tap(find.byKey(const Key('reward-pay-uid:u1')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('reward-amount')))
            .controller!
            .text,
        '50',
      );
      await tester.tap(find.byKey(const Key('reward-pay')));
      await tester.pumpAndSettle();
      expect(store.payouts.single.amount, 50);
      expect(store.payouts.single.staffKey, 'uid:u1');
      expect(expenses.expenses.single.kind, 'Staff reward');
      expect(expenses.expenses.single.amount, 50);
      expect(sums(), 'Earned ₹50 from ratings. All of it is paid.');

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
      expect(
        sums(),
        'Earned ₹50 from ratings. ₹0 paid, so ₹50 is still to give.',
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
      // Stars only: nothing to show beyond them.
      expect(find.byKey(const Key('ratings-details')), findsNothing);
    });
  });
}
