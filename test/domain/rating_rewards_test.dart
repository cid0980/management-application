// RATING REWARDS (owner, 2026-12-22)
//
// The owner sets rupees per star count; each answered rating gives that
// amount to the staff member of its repair; the owner pays it out as a
// "Staff reward" expense. These hold down what was earned, paid and due.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/rating_repository.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/ratings/rating.dart';
import 'package:fm_shop/domain/ratings/rating_rewards.dart';
import 'package:fm_shop/domain/ratings/rating_parts.dart';
import 'package:fm_shop/domain/reports/cash_book.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/rating_reward_rates.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

final _jobs = {
  'o1': const ServiceOrder(
    id: 'o1',
    technician: 'Kumar',
    technicianUid: 'u1',
    status: 'Completed',
  ),
  'o2': const ServiceOrder(
    id: 'o2',
    technician: 'Kumar',
    technicianUid: 'u1',
    status: 'Completed',
  ),
  'o3': const ServiceOrder(id: 'o3', technician: 'Selvi', status: 'Completed'),
  // Outside labour only: nobody of the shop's own earns it.
  'o4': const ServiceOrder(
    id: 'o4',
    outsideLabourBy: 'Ravi Repairs',
    status: 'Completed',
  ),
};
ServiceOrder? _jobOf(String id) => _jobs[id];

final _set = DateTime(2026, 12, 1, 10);

/// 5 stars = 50, 4 = 20, 1 to 3 = nothing, saved at 10:00 on 1 Dec.
final _rates = [
  RatingRewardRates(from: _set, amounts: const [0, 0, 0, 20, 50]),
];

Rating _rated(String token, String order, int? stars, {DateTime? at}) => Rating(
  token: token,
  shopId: 's1',
  orderId: order,
  stars: stars,
  ratedAt: stars == null ? null : (at ?? _set.add(const Duration(hours: 1))),
);

const _owner = ExpenseActor(uid: 'own', isAdmin: true, name: 'Asen');

/// Bill b1 is Priya's; b2 has nobody named.
Sale? _billOf(String id) => switch (id) {
  'b1' => Sale(id: 'b1', items: const [], soldBy: 'Priya', soldByUid: 'u9'),
  'b2' => const Sale(id: 'b2', items: []),
  _ => null,
};

Rating _bill(String token, String saleId, int stars, {int? helped}) => Rating(
  token: token,
  shopId: 's1',
  orderId: '',
  saleId: saleId,
  stars: stars,
  partStars: {RatingPart.who: ?helped},
  ratedAt: _set.add(const Duration(hours: 1)),
);

void main() {
  group('what a rating earns', () {
    test('by its stars, at the amounts the owner set', () {
      expect(rewardForRating(_rated('a', 'o1', 5), _rates), 50);
      expect(rewardForRating(_rated('b', 'o1', 4), _rates), 20);
      expect(rewardForRating(_rated('c', 'o1', 3), _rates), 0);
      expect(rewardForRating(_rated('d', 'o1', 1), _rates), 0);
    });

    test('a rating answered on the shop phone earns nothing '
        '(flow review #8)', () {
      final r = _rated('a', 'o1', 5).markedAtCounter();
      expect(r.answered, isTrue);
      expect(rewardForRating(r, _rates), 0);
    });

    test('stars alone are enough: no extra answer is needed', () {
      final r = _rated('a', 'o1', 5);
      expect(r.picked, isEmpty);
      expect(rewardForRating(r, _rates), 50);
    });

    test('a link not answered yet earns nothing', () {
      expect(rewardForRating(_rated('a', 'o1', null), _rates), 0);
    });

    test('nothing set: nothing earned, for every shop to start with', () {
      expect(rewardForRating(_rated('a', 'o1', 5), const []), 0);
      expect(ShopSettings().rewardsRatings, isFalse);
      expect(ShopSettings().ratingRewardAmounts, [0, 0, 0, 0, 0]);
    });

    test('a rating given before the amounts were saved earns nothing', () {
      final old = _rated(
        'a',
        'o1',
        5,
        at: _set.subtract(const Duration(days: 30)),
      );
      expect(rewardForRating(old, _rates), 0);
    });

    test('a change counts from when it is saved; older ratings keep what '
        'they earned', () {
      final later = withRewardAmounts(_rates, const [
        0,
        0,
        0,
        10,
        100,
      ], _set.add(const Duration(days: 1)));
      final before = _rated('a', 'o1', 5);
      final after = _rated('b', 'o1', 5, at: _set.add(const Duration(days: 2)));
      expect(rewardForRating(before, later), 50);
      expect(rewardForRating(after, later), 100);
    });

    test('saving the same amounts again adds nothing to the history', () {
      final again = withRewardAmounts(_rates, const [
        0,
        0,
        0,
        20,
        50,
      ], DateTime(2027));
      expect(again, hasLength(1));
    });

    test('amounts are whole rupees, never below 0', () {
      expect(cleanRewardAmounts([-5, 2.6, 'x', 30]), [0, 3, 0, 30, 0]);
    });

    test('the history survives a save and a load of the settings', () {
      final s = ShopSettings(ratingRewards: _rates);
      final back = ShopSettings.fromMap(s.toMap());
      expect(back.ratingRewardAmounts, [0, 0, 0, 20, 50]);
      expect(back.ratingRewards.single.from.isAtSameMomentAs(_set), isTrue);
    });
  });

  group('each staff member', () {
    final ratings = [
      _rated('a', 'o1', 5),
      _rated('b', 'o2', 4),
      _rated('c', 'o3', 5),
      _rated('d', 'o4', 5),
      _rated('e', 'o1', null),
    ];

    test('earns from their own repairs; outside labour earns for nobody', () {
      final w = rewardWallets(
        ratings: ratings,
        orderOf: _jobOf,
        saleOf: _billOf,
        rates: _rates,
        payouts: const [],
      );
      expect(walletFor('uid:u1', w).earned, 70);
      expect(walletFor('uid:u1', w).rewarded, 2);
      expect(walletFor('name:selvi', w).earned, 50);
      expect(w.map((x) => x.key), isNot(contains('')));
      expect(w, hasLength(2));
    });

    test('paying moves due down by the amount paid, never below 0', () {
      final w = rewardWallets(
        ratings: ratings,
        orderOf: _jobOf,
        saleOf: _billOf,
        rates: _rates,
        payouts: [
          RewardPayout(
            id: 'p1',
            staffKey: 'uid:u1',
            amount: 50,
            at: DateTime(2026, 12, 2),
          ),
        ],
      );
      expect(walletFor('uid:u1', w).paid, 50);
      expect(walletFor('uid:u1', w).due, 20);
      expect(payoutBlock(30, walletFor('uid:u1', w)), PayoutBlock.moreThanDue);
      expect(payoutBlock(0, walletFor('uid:u1', w)), PayoutBlock.noAmount);
      expect(payoutBlock(20, walletFor('uid:u1', w)), isNull);
    });

    test('a rating deleted by the owner lowers what was earned', () {
      final w = rewardWallets(
        ratings: ratings.where((r) => r.token != 'a'),
        orderOf: _jobOf,
        saleOf: _billOf,
        rates: _rates,
        payouts: const [],
      );
      expect(walletFor('uid:u1', w).earned, 20);
    });

    test('the same rating read twice (a sync, a second phone) counts once', () {
      // One rating is one record: the list holds it once, whatever happens.
      final store = InMemoryRatingStore(
        shopId: 's1',
        seed: [_rated('a', 'o1', 5)],
      );
      expect(
        walletFor(
          'uid:u1',
          rewardWallets(
            ratings: store.ratings,
            orderOf: _jobOf,
            saleOf: _billOf,
            rates: _rates,
            payouts: const [],
          ),
        ).earned,
        50,
      );
    });
  });

  group('one job earns once, however many links it had (R-129)', () {
    List<RewardWallet> of(List<Rating> ratings) => rewardWallets(
      ratings: ratings,
      orderOf: _jobOf,
      saleOf: _billOf,
      rates: _rates,
      payouts: const [],
    );
    final early = _set.add(const Duration(hours: 1));
    final after = _set.add(const Duration(hours: 5));

    test('two answered links of one repair: only the earliest counts', () {
      final ratings = [
        _rated('z', 'o1', 4, at: after),
        _rated('y', 'o1', 5, at: early),
      ];
      expect(countedRatingTokens(ratings), {'y'});
      final w = walletFor('uid:u1', of(ratings));
      expect(w.earned, 50);
      expect(w.rewarded, 1);
    });

    test('the same time goes by token, the same on every phone', () {
      final ratings = [
        _rated('b', 'o1', 5, at: early),
        _rated('a', 'o1', 4, at: early),
      ];
      expect(countedRatingTokens(ratings), {'a'});
      expect(walletFor('uid:u1', of(ratings)).earned, 20);
    });

    test('a bill rated twice earns once too', () {
      final ratings = [_bill('a', 'b1', 5), _bill('b', 'b1', 5)];
      expect(countedRatingTokens(ratings), {'a'});
      expect(walletFor('uid:u9', of(ratings)).earned, 50);
    });

    test('a link not answered yet does not use up the job', () {
      final ratings = [
        _rated('a', 'o1', null),
        _rated('b', 'o1', 5, at: after),
      ];
      expect(countedRatingTokens(ratings), {'b'});
      expect(walletFor('uid:u1', of(ratings)).earned, 50);
    });

    test('an earlier answer at the counter uses up the job, though it '
        'earned nothing', () {
      final ratings = [
        _rated('a', 'o1', 5, at: early).markedAtCounter(),
        _rated('b', 'o1', 5, at: after),
      ];
      expect(countedRatingTokens(ratings), {'a'});
      expect(of(ratings), isEmpty);
    });

    test('different jobs each count', () {
      final ratings = [
        _rated('a', 'o1', 5),
        _rated('b', 'o2', 5),
        _bill('c', 'b1', 5),
      ];
      expect(countedRatingTokens(ratings), {'a', 'b', 'c'});
    });
  });

  group('a seller', () {
    List<RewardWallet> of(List<Rating> ratings) => rewardWallets(
      ratings: ratings,
      orderOf: _jobOf,
      saleOf: _billOf,
      rates: _rates,
      payouts: const [],
    );

    test('earns from the bills they made', () {
      final w = walletFor('uid:u9', of([_bill('a', 'b1', 5)]));
      expect(w.earned, 50);
      expect(w.name, 'Priya');
    });

    test('by the "who helped" stars, the ones their name shows', () {
      expect(
        walletFor('uid:u9', of([_bill('a', 'b1', 5, helped: 4)])).earned,
        20,
      );
      expect(
        walletFor('uid:u9', of([_bill('a', 'b1', 2, helped: 5)])).earned,
        50,
      );
    });

    test('no name on the bill, or a bill not known: nobody earns', () {
      expect(of([_bill('a', 'b2', 5), _bill('b', 'gone', 5)]), isEmpty);
    });
  });

  group('paying out', () {
    test('never more than is due at that moment, even from a sheet opened '
        'before another payment', () async {
      final expenses = InMemoryExpenseStore(seed: const []);
      final store = InMemoryRatingStore(shopId: 's1');
      RewardPayout pay(num amount) => RewardPayout(
        id: '',
        staffKey: 'uid:u1',
        amount: amount,
        at: DateTime(2026, 12, 2),
        method: 'Cash',
      );
      await store.payReward(
        pay(50),
        earned: 70,
        expenses: expenses,
        actor: _owner,
      );
      await expectLater(
        store.payReward(pay(50), earned: 70, expenses: expenses, actor: _owner),
        throwsA(isA<RewardMoreThanDue>().having((e) => e.due, 'due', 20)),
      );
      expect(store.payouts, hasLength(1));
      expect(expenses.expenses, hasLength(1));
    });

    test('a payout is one "Staff reward" expense in money out, once; undo '
        'takes back both', () async {
      final expenses = InMemoryExpenseStore(seed: const []);
      final store = InMemoryRatingStore(
        shopId: 's1',
        seed: [_rated('a', 'o1', 5), _rated('b', 'o2', 4)],
      );
      final day = DateTime(2026, 12, 2, 11);
      await store.payReward(
        RewardPayout(
          id: '',
          staffKey: 'uid:u1',
          staffName: 'Kumar',
          amount: 70,
          at: day,
          method: 'Cash',
        ),
        expenses: expenses,
        actor: _owner,
      );
      expect(store.payouts, hasLength(1));
      final payout = store.payouts.single;
      final e = expenses.byId(payout.expenseId)!;
      expect(e.kind, kStaffRewardKind);
      expect(e.amount, 70);
      expect(isRatingRewardLink(e.link), isTrue);

      final w = rewardWallets(
        ratings: store.ratings,
        orderOf: _jobOf,
        saleOf: _billOf,
        rates: _rates,
        payouts: store.payouts,
      );
      expect(walletFor('uid:u1', w).due, 0);

      final book = buildCashBook(
        range: DateRange.day(day),
        sales: const [],
        orders: const [],
        stock: const [],
        expenses: expenses.expenses,
      );
      expect(book.moneyOut, 70);

      await store.undoPayout(payout, expenses: expenses, actor: _owner);
      expect(store.payouts, isEmpty);
      expect(expenses.byId(payout.expenseId), isNull);
      final after = buildCashBook(
        range: DateRange.day(day),
        sales: const [],
        orders: const [],
        stock: const [],
        expenses: expenses.expenses,
      );
      expect(after.moneyOut, 0);
    });

    test('staff cannot pay a reward out', () async {
      final store = InMemoryRatingStore(shopId: 's1');
      await expectLater(
        () => store.payReward(
          RewardPayout(
            id: '',
            staffKey: 'uid:u1',
            amount: 50,
            at: DateTime(2026, 12, 2),
          ),
          expenses: InMemoryExpenseStore(seed: const []),
          actor: const ExpenseActor(uid: 'u2', isAdmin: false),
        ),
        throwsA(isA<RewardNotPaid>()),
      );
    });
  });

  group('bug review, 23 December', () {
    test('a long history keeps its first save, so old ratings never drop to 0', () {
      var history = <RatingRewardRates>[];
      final start = DateTime.utc(2026, 1, 1);
      for (var i = 0; i < kRatingRewardHistory + 20; i++) {
        history = withRewardAmounts(history, [0, 0, 0, 0, 10 + i], start.add(Duration(days: i)));
      }
      expect(history.length, kRatingRewardHistory);
      expect(history.first.from, start);
      // Answered on day 3, whose save was dropped: earns by the first save
      // still kept before it, not nothing.
      expect(rewardAt(history, 5, start.add(const Duration(days: 3, hours: 1))), 10);
      // Before the very first save: nothing, as always.
      expect(rewardAt(history, 5, start.subtract(const Duration(days: 1))), 0);
    });

    test('the next payout id follows what was paid, so two phones paying from the same point clash', () {
      final a = nextRewardPayoutId('uid:u1', ['x', 'y']);
      expect(nextRewardPayoutId('uid:u1', ['y', 'x']), a);
      expect(nextRewardPayoutId('uid:u1', ['x']), isNot(a));
      expect(nextRewardPayoutId('uid:u2', ['x', 'y']), isNot(a));
      expect(a, isNot(contains('/')));
    });
  });

  test("the payslip's reward line: paid to them in that month only "
      '(flow review 43)', () {
    RewardPayout pay(String id, String key, num amount, DateTime at) =>
        RewardPayout(id: id, staffKey: key, amount: amount, at: at);
    final payouts = [
      pay('a', 'uid:u1', 50, DateTime(2026, 11, 3)),
      pay('b', 'uid:u1', 20, DateTime(2026, 11, 30, 18)),
      pay('c', 'uid:u1', 40, DateTime(2026, 12, 1)),
      pay('d', 'uid:u2', 90, DateTime(2026, 11, 10)),
    ];
    expect(rewardPaidIn('uid:u1', payouts, year: 2026, month: 11), 70);
    expect(rewardPaidIn('uid:u1', payouts, year: 2026, month: 12), 40);
    expect(rewardPaidIn('uid:u1', payouts, year: 2026, month: 10), 0);
  });
}

